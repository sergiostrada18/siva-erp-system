"""
API endpoints para monitoreo de cámaras y dispositivos de red
"""
from fastapi import APIRouter, Depends, HTTPException, BackgroundTasks
from typing import List, Optional
import asyncio
import aiohttp
import socket
from datetime import datetime, timedelta
import subprocess
import platform
from concurrent.futures import ThreadPoolExecutor

from ....core.security import get_current_active_user
from ....models.user import User
from ....models.it_asset import ITAsset, AssetType, AssetStatus
from ....schemas.it_schemas import CameraStatusResponse, NetworkScanResult, ITAssetResponse

router = APIRouter()

# Pool de threads para operaciones de red bloqueantes
executor = ThreadPoolExecutor(max_workers=10)

async def ping_ip(ip_address: str, timeout: int = 3) -> tuple[bool, float]:
    """
    Hacer ping a una dirección IP y retornar si está accesible y el tiempo de respuesta
    """
    try:
        def ping_sync():
            system = platform.system().lower()
            if system == "windows":
                cmd = ["ping", "-n", "1", "-w", str(timeout * 1000), ip_address]
            else:
                cmd = ["ping", "-c", "1", "-W", str(timeout), ip_address]
            
            try:
                start_time = datetime.now()
                result = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout + 1)
                end_time = datetime.now()
                
                if result.returncode == 0:
                    response_time = (end_time - start_time).total_seconds() * 1000  # ms
                    return True, response_time
                else:
                    return False, 0.0
            except subprocess.TimeoutExpired:
                return False, 0.0
            except Exception:
                return False, 0.0
        
        # Ejecutar ping en thread pool para no bloquear el loop asyncio
        loop = asyncio.get_event_loop()
        is_reachable, response_time = await loop.run_in_executor(executor, ping_sync)
        return is_reachable, response_time
        
    except Exception:
        return False, 0.0

async def check_http_service(ip_address: str, port: int = 80, timeout: int = 5) -> bool:
    """
    Verificar si un servicio HTTP está disponible en la IP
    """
    try:
        timeout_config = aiohttp.ClientTimeout(total=timeout)
        async with aiohttp.ClientSession(timeout=timeout_config) as session:
            url = f"http://{ip_address}:{port}"
            async with session.get(url) as response:
                return response.status < 500
    except Exception:
        return False

@router.get("/cameras/status", response_model=List[CameraStatusResponse])
async def get_cameras_status(
    current_user: User = Depends(get_current_active_user)
):
    """
    Obtener el estado de todas las cámaras (ping status)
    """
    try:
        # Buscar todas las cámaras
        cameras = await ITAsset.find({
            "asset_type": AssetType.CAMERA,
            "status": {"$ne": AssetStatus.RETIRED}
        }).to_list()
        
        camera_status_list = []
        
        for camera in cameras:
            status_response = CameraStatusResponse(
                asset_id=str(camera.id),
                asset_code=camera.asset_code,
                name=camera.name,
                ip_address=None,
                last_ping=camera.camera_specs.last_ping if camera.camera_specs else None,
                ping_status=camera.camera_specs.ping_status if camera.camera_specs else False,
                response_time_ms=None,
                status_message="Sin dirección IP configurada"
            )
            
            # Verificar si tiene IP configurada
            if camera.camera_specs and camera.camera_specs.ip_address:
                status_response.ip_address = camera.camera_specs.ip_address
                
                # Hacer ping
                is_reachable, response_time = await ping_ip(camera.camera_specs.ip_address)
                
                status_response.ping_status = is_reachable
                status_response.response_time_ms = response_time if is_reachable else None
                
                if is_reachable:
                    status_response.status_message = f"En línea ({response_time:.1f}ms)"
                else:
                    status_response.status_message = "Sin respuesta"
                
                # Actualizar estado en la base de datos
                camera.camera_specs.ping_status = is_reachable
                camera.camera_specs.last_ping = datetime.utcnow()
                await camera.save()
            
            camera_status_list.append(status_response)
        
        return camera_status_list
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")

@router.post("/cameras/{camera_id}/ping", response_model=CameraStatusResponse)
async def ping_camera(
    camera_id: str,
    current_user: User = Depends(get_current_active_user)
):
    """
    Hacer ping a una cámara específica
    """
    try:
        from beanie import PydanticObjectId
        
        camera = await ITAsset.get(PydanticObjectId(camera_id))
        if not camera:
            raise HTTPException(status_code=404, detail="Cámara no encontrada")
        
        if camera.asset_type != AssetType.CAMERA:
            raise HTTPException(status_code=400, detail="El activo no es una cámara")
        
        if not camera.camera_specs or not camera.camera_specs.ip_address:
            raise HTTPException(status_code=400, detail="Cámara sin dirección IP configurada")
        
        # Hacer ping
        is_reachable, response_time = await ping_ip(camera.camera_specs.ip_address)
        
        # Actualizar estado en la base de datos
        camera.camera_specs.ping_status = is_reachable
        camera.camera_specs.last_ping = datetime.utcnow()
        await camera.save()
        
        status_message = f"En línea ({response_time:.1f}ms)" if is_reachable else "Sin respuesta"
        
        return CameraStatusResponse(
            asset_id=str(camera.id),
            asset_code=camera.asset_code,
            name=camera.name,
            ip_address=camera.camera_specs.ip_address,
            last_ping=camera.camera_specs.last_ping,
            ping_status=is_reachable,
            response_time_ms=response_time if is_reachable else None,
            status_message=status_message
        )
        
    except ValueError:
        raise HTTPException(status_code=400, detail="ID de cámara inválido")
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")

@router.get("/cameras/offline", response_model=List[CameraStatusResponse])
async def get_offline_cameras(
    current_user: User = Depends(get_current_active_user)
):
    """
    Obtener lista de cámaras que están offline
    """
    try:
        # Buscar cámaras con ping_status = False
        cameras = await ITAsset.find({
            "asset_type": AssetType.CAMERA,
            "status": {"$ne": AssetStatus.RETIRED},
            "camera_specs.ping_status": False
        }).to_list()
        
        offline_cameras = []
        
        for camera in cameras:
            if camera.camera_specs and camera.camera_specs.ip_address:
                status_response = CameraStatusResponse(
                    asset_id=str(camera.id),
                    asset_code=camera.asset_code,
                    name=camera.name,
                    ip_address=camera.camera_specs.ip_address,
                    last_ping=camera.camera_specs.last_ping,
                    ping_status=camera.camera_specs.ping_status,
                    response_time_ms=None,
                    status_message="Sin respuesta"
                )
                offline_cameras.append(status_response)
        
        return offline_cameras
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")

@router.post("/network/scan")
async def scan_network_range(
    ip_range: str,
    background_tasks: BackgroundTasks,
    current_user: User = Depends(get_current_active_user)
):
    """
    Escanear un rango de IPs para detectar dispositivos activos
    Ejemplo: 192.168.1.1-192.168.1.254 o 192.168.1.0/24
    """
    try:
        import ipaddress
        
        # Parsear rango de IPs
        if '/' in ip_range:
            # Formato CIDR (192.168.1.0/24)
            network = ipaddress.IPv4Network(ip_range, strict=False)
            ip_list = [str(ip) for ip in network.hosts()]
        elif '-' in ip_range:
            # Formato rango (192.168.1.1-192.168.1.254)
            start_ip, end_ip = ip_range.split('-')
            start = ipaddress.IPv4Address(start_ip.strip())
            end = ipaddress.IPv4Address(end_ip.strip())
            ip_list = [str(ipaddress.IPv4Address(i)) for i in range(int(start), int(end) + 1)]
        else:
            # IP única
            ip_list = [ip_range]
        
        if len(ip_list) > 254:
            raise HTTPException(status_code=400, detail="Rango demasiado grande (máximo 254 IPs)")
        
        async def scan_ip(ip: str) -> NetworkScanResult:
            is_reachable, response_time = await ping_ip(ip, timeout=2)
            
            # Buscar si existe un activo con esta IP
            asset = await ITAsset.find_one({
                "$or": [
                    {"camera_specs.ip_address": ip},
                    {"network_specs.ip_address": ip},
                    {"computer_specs.ip_address": ip},
                    {"printer_specs.ip_address": ip}
                ]
            })
            
            asset_response = None
            if asset:
                asset_response = ITAssetResponse(**asset.dict())
            
            return NetworkScanResult(
                ip_address=ip,
                is_reachable=is_reachable,
                response_time_ms=response_time if is_reachable else None,
                asset_found=asset_response
            )
        
        # Escanear IPs en paralelo (en lotes para no sobrecargar)
        batch_size = 20
        results = []
        
        for i in range(0, len(ip_list), batch_size):
            batch = ip_list[i:i + batch_size]
            batch_results = await asyncio.gather(*[scan_ip(ip) for ip in batch])
            results.extend(batch_results)
        
        # Filtrar solo IPs que respondieron
        active_ips = [result for result in results if result.is_reachable]
        
        return {
            "total_scanned": len(ip_list),
            "active_found": len(active_ips),
            "results": active_ips
        }
        
    except ValueError as e:
        raise HTTPException(status_code=400, detail=f"Formato de IP inválido: {str(e)}")
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")

@router.post("/devices/bulk-ping")
async def bulk_ping_devices(
    asset_types: List[AssetType] = None,
    current_user: User = Depends(get_current_active_user)
):
    """
    Hacer ping masivo a dispositivos con IP configurada
    """
    try:
        # Filtros para dispositivos con IP
        filters = {
            "status": {"$ne": AssetStatus.RETIRED},
            "$or": [
                {"camera_specs.ip_address": {"$exists": True, "$ne": None}},
                {"network_specs.ip_address": {"$exists": True, "$ne": None}},
                {"computer_specs.ip_address": {"$exists": True, "$ne": None}},
                {"printer_specs.ip_address": {"$exists": True, "$ne": None}}
            ]
        }
        
        if asset_types:
            filters["asset_type"] = {"$in": asset_types}
        
        devices = await ITAsset.find(filters).to_list()
        
        async def ping_device(device: ITAsset) -> dict:
            ip_address = None
            
            # Obtener IP según el tipo de dispositivo
            if device.camera_specs and device.camera_specs.ip_address:
                ip_address = device.camera_specs.ip_address
            elif device.network_specs and device.network_specs.ip_address:
                ip_address = device.network_specs.ip_address
            elif device.computer_specs and device.computer_specs.ip_address:
                ip_address = device.computer_specs.ip_address
            elif device.printer_specs and device.printer_specs.ip_address:
                ip_address = device.printer_specs.ip_address
            
            if not ip_address:
                return {
                    "asset_id": str(device.id),
                    "asset_code": device.asset_code,
                    "name": device.name,
                    "asset_type": device.asset_type,
                    "status": "no_ip",
                    "ip_address": None
                }
            
            is_reachable, response_time = await ping_ip(ip_address, timeout=3)
            
            # Actualizar estado según el tipo de dispositivo
            if device.camera_specs:
                device.camera_specs.ping_status = is_reachable
                device.camera_specs.last_ping = datetime.utcnow()
            
            await device.save()
            
            return {
                "asset_id": str(device.id),
                "asset_code": device.asset_code,
                "name": device.name,
                "asset_type": device.asset_type,
                "ip_address": ip_address,
                "status": "online" if is_reachable else "offline",
                "response_time_ms": response_time if is_reachable else None,
                "last_checked": datetime.utcnow().isoformat()
            }
        
        # Ping devices en lotes
        batch_size = 15
        all_results = []
        
        for i in range(0, len(devices), batch_size):
            batch = devices[i:i + batch_size]
            batch_results = await asyncio.gather(*[ping_device(device) for device in batch])
            all_results.extend(batch_results)
        
        # Estadísticas
        online_count = len([r for r in all_results if r.get("status") == "online"])
        offline_count = len([r for r in all_results if r.get("status") == "offline"])
        no_ip_count = len([r for r in all_results if r.get("status") == "no_ip"])
        
        return {
            "total_devices": len(all_results),
            "online": online_count,
            "offline": offline_count,
            "no_ip_configured": no_ip_count,
            "results": all_results
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")

@router.get("/monitoring/dashboard")
async def get_monitoring_dashboard(
    current_user: User = Depends(get_current_active_user)
):
    """
    Dashboard de monitoreo con estadísticas de dispositivos de red
    """
    try:
        # Estadísticas de cámaras
        total_cameras = await ITAsset.count({"asset_type": AssetType.CAMERA})
        online_cameras = await ITAsset.count({
            "asset_type": AssetType.CAMERA,
            "camera_specs.ping_status": True
        })
        offline_cameras = await ITAsset.count({
            "asset_type": AssetType.CAMERA,
            "camera_specs.ping_status": False,
            "camera_specs.ip_address": {"$exists": True, "$ne": None}
        })
        
        # Dispositivos de red
        network_devices = await ITAsset.count({
            "asset_type": {"$in": [AssetType.ROUTER, AssetType.SWITCH, AssetType.FIREWALL, AssetType.ACCESS_POINT]}
        })
        
        # Impresoras
        total_printers = await ITAsset.count({"asset_type": AssetType.PRINTER})
        network_printers = await ITAsset.count({
            "asset_type": AssetType.PRINTER,
            "printer_specs.is_network_printer": True
        })
        
        # Últimas verificaciones de cámaras
        recent_camera_checks = await ITAsset.find({
            "asset_type": AssetType.CAMERA,
            "camera_specs.last_ping": {"$exists": True}
        }).sort([("camera_specs.last_ping", -1)]).limit(10).to_list()
        
        # Cámaras que no han sido verificadas recientemente (más de 24 horas)
        stale_threshold = datetime.utcnow() - timedelta(hours=24)
        stale_cameras = await ITAsset.count({
            "asset_type": AssetType.CAMERA,
            "camera_specs.ip_address": {"$exists": True, "$ne": None},
            "$or": [
                {"camera_specs.last_ping": {"$lt": stale_threshold}},
                {"camera_specs.last_ping": {"$exists": False}}
            ]
        })
        
        return {
            "cameras": {
                "total": total_cameras,
                "online": online_cameras,
                "offline": offline_cameras,
                "stale_checks": stale_cameras
            },
            "network_devices": {
                "total": network_devices
            },
            "printers": {
                "total": total_printers,
                "network_printers": network_printers
            },
            "recent_checks": [
                {
                    "asset_id": str(camera.id),
                    "asset_code": camera.asset_code,
                    "name": camera.name,
                    "ip_address": camera.camera_specs.ip_address if camera.camera_specs else None,
                    "last_ping": camera.camera_specs.last_ping if camera.camera_specs else None,
                    "ping_status": camera.camera_specs.ping_status if camera.camera_specs else False
                }
                for camera in recent_camera_checks
            ]
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")
