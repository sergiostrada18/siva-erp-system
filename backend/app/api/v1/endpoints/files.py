from fastapi import APIRouter, Depends, HTTPException, UploadFile, File, Form, Request
from fastapi.responses import FileResponse
from typing import List, Optional
import os
import shutil
from pathlib import Path
import uuid
from datetime import datetime

from app.core.security import get_current_user
from app.models.user import User
from app.models.employee import Employee
from app.core.config import settings
from app.services.audit_service import AuditService, ActionType

router = APIRouter()

# Endpoint de prueba
@router.get("/test")
async def test_files_endpoint():
    """Endpoint de prueba para verificar que el router funciona"""
    return {"message": "Files endpoint is working", "timestamp": datetime.utcnow().isoformat()}

# Configuración de archivos
ALLOWED_EXTENSIONS = {
    '.pdf', '.png', '.jpg', '.jpeg', '.doc', '.docx', '.txt',
    '.xls', '.xlsx', '.ppt', '.pptx', '.gif', '.bmp',
    '.zip', '.rar', '.7z', '.mp4', '.avi', '.mov', '.mp3', '.wav', '.flac'
}
MAX_FILE_SIZE = 10 * 1024 * 1024  # 10 MB
UPLOAD_DIRECTORY = Path("uploads/employee_files")

# Crear directorio de subida si no existe
UPLOAD_DIRECTORY.mkdir(parents=True, exist_ok=True)


def validate_file(file: UploadFile) -> None:
    """Validar archivo subido"""
    # Verificar extensión
    file_extension = Path(file.filename).suffix.lower()
    if file_extension not in ALLOWED_EXTENSIONS:
        raise HTTPException(
            status_code=400,
            detail=f"Tipo de archivo no permitido. Extensiones permitidas: {', '.join(ALLOWED_EXTENSIONS)}"
        )
    
    # Verificar tamaño (FastAPI ya valida el tamaño del contenido)
    # Pero podemos agregar validación adicional si es necesario


@router.post("/employee/{employee_id}/files/upload")
async def upload_employee_file(
    employee_id: str,
    file: UploadFile = File(...),
    description: Optional[str] = Form(None),
    category: Optional[str] = Form("general"),
    current_user: User = Depends(get_current_user),
    request: Request = None
):
    """Subir un archivo al expediente del empleado"""
    
    # Validar archivo
    validate_file(file)
    
    # Verificar que el empleado existe
    employee = await Employee.get(employee_id)
    if not employee:
        raise HTTPException(status_code=404, detail="Empleado no encontrado")
    
    # Generar nombre único para el archivo
    file_extension = Path(file.filename).suffix.lower()
    unique_filename = f"{uuid.uuid4()}{file_extension}"
    
    # Crear directorio específico para el empleado
    employee_dir = UPLOAD_DIRECTORY / employee_id
    employee_dir.mkdir(exist_ok=True)
    
    # Ruta completa del archivo
    file_path = employee_dir / unique_filename
    
    try:
        # Guardar archivo
        with open(file_path, "wb") as buffer:
            shutil.copyfileobj(file.file, buffer)
        
        # Crear registro del archivo en el empleado
        file_record = {
            "id": str(uuid.uuid4()),
            "filename": file.filename,
            "stored_filename": unique_filename,
            "description": description,
            "category": category,
            "file_size": os.path.getsize(file_path),
            "content_type": file.content_type,
            "uploaded_by": current_user.email,
            "uploaded_at": datetime.utcnow().isoformat(),
            "file_path": str(file_path.relative_to(UPLOAD_DIRECTORY.parent))
        }
        
        # Agregar el archivo al empleado
        if not hasattr(employee, 'files') or employee.files is None:
            employee.files = []
        
        employee.files.append(file_record)
        await employee.save()
        
        # Registrar auditoría
        await AuditService.log_action(
            action_type=ActionType.FILE_UPLOAD,
            description=f"Archivo subido: {file.filename}",
            user=current_user,
            request=request,
            resource_type="employee_file",
            resource_id=employee_id,
            resource_name=file.filename
        )
        
        # Log de subida de archivo
        await AuditService.log_file_action(
            action_type=ActionType.FILE_UPLOAD,
            filename=file.filename,
            employee_id=employee_id,
            user=current_user,
            request=request,
            metadata={"description": description, "category": category}
        )
        
        return {
            "message": "Archivo subido exitosamente",
            "file_id": file_record["id"],
            "filename": file.filename,
            "size": file_record["file_size"]
        }
        
    except Exception as e:
        # Limpiar archivo si hubo error
        if file_path.exists():
            file_path.unlink()
        raise HTTPException(status_code=500, detail=f"Error al subir archivo: {str(e)}")


@router.get("/employee/{employee_id}/files")
async def get_employee_files(
    employee_id: str,
    current_user: User = Depends(get_current_user),
    request: Request = None
):
    """Obtener lista de archivos del empleado"""
    
    try:
        employee = await Employee.get(employee_id)
        if not employee:
            raise HTTPException(status_code=404, detail="Empleado no encontrado")
        
        # Verificar si el empleado tiene el campo files
        files = []
        if hasattr(employee, 'files') and employee.files is not None:
            files = employee.files
        
        # Verificar que los archivos existan físicamente
        valid_files = []
        for file_record in files:
            try:
                file_path = UPLOAD_DIRECTORY.parent / file_record.get('file_path', '')
                if file_path.exists():
                    valid_files.append(file_record)
            except Exception:
                # Si hay error al verificar el archivo, lo omitimos
                continue
        
        # Log de consulta de archivos
        await AuditService.log_file_action(
            action_type=ActionType.FILE_VIEW if hasattr(ActionType, 'FILE_VIEW') else ActionType.FILE_DOWNLOAD,
            filename='*',
            employee_id=employee_id,
            user=current_user,
            request=request,
            metadata={"action": "list_files"}
        )
        
        return {"files": valid_files}
    
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.get("/employee/{employee_id}/files/{file_id}/download")
async def download_employee_file(
    employee_id: str,
    file_id: str,
    current_user: User = Depends(get_current_user),
    request: Request = None
):
    """Descargar archivo del empleado"""
    
    employee = await Employee.get(employee_id)
    if not employee:
        raise HTTPException(status_code=404, detail="Empleado no encontrado")
    
    files = getattr(employee, 'files', []) or []
    file_record = next((f for f in files if f['id'] == file_id), None)
    
    if not file_record:
        raise HTTPException(status_code=404, detail="Archivo no encontrado")
    
    file_path = UPLOAD_DIRECTORY.parent / file_record['file_path']
    
    if not file_path.exists():
        raise HTTPException(status_code=404, detail="Archivo físico no encontrado")
    
    # Log de descarga de archivo
    await AuditService.log_file_action(
        action_type=ActionType.FILE_DOWNLOAD,
        filename=file_record['filename'],
        employee_id=employee_id,
        user=current_user,
        request=request,
        metadata={"file_id": file_id}
    )
    
    return FileResponse(
        path=file_path,
        filename=file_record['filename'],
        media_type=file_record.get('content_type', 'application/octet-stream')
    )


@router.delete("/employee/{employee_id}/files/{file_id}")
async def delete_employee_file(
    employee_id: str,
    file_id: str,
    current_user: User = Depends(get_current_user),
    request: Request = None
):
    """Eliminar archivo del empleado"""
    
    employee = await Employee.get(employee_id)
    if not employee:
        raise HTTPException(status_code=404, detail="Empleado no encontrado")
    
    files = getattr(employee, 'files', []) or []
    file_record = next((f for f in files if f['id'] == file_id), None)
    
    if not file_record:
        raise HTTPException(status_code=404, detail="Archivo no encontrado")
    
    # Eliminar archivo físico
    file_path = UPLOAD_DIRECTORY.parent / file_record['file_path']
    if file_path.exists():
        file_path.unlink()
    
    # Eliminar registro del empleado
    employee.files = [f for f in files if f['id'] != file_id]
    await employee.save()
    
    # Registrar auditoría
    await AuditService.log_action(
        action_type=ActionType.FILE_DELETE,
        description=f"Archivo eliminado: {file_record['filename']}",
        user=current_user,
        request=request,
        resource_type="employee_file",
        resource_id=employee_id,
        resource_name=file_record['filename']
    )
    
    return {"message": "Archivo eliminado exitosamente"}


@router.put("/employee/{employee_id}/files/{file_id}")
async def update_employee_file(
    employee_id: str,
    file_id: str,
    description: Optional[str] = Form(None),
    category: Optional[str] = Form(None),
    current_user: User = Depends(get_current_user),
    request: Request = None
):
    """Actualizar información de un archivo del empleado"""
    
    employee = await Employee.get(employee_id)
    if not employee:
        raise HTTPException(status_code=404, detail="Empleado no encontrado")
    
    files = getattr(employee, 'files', []) or []
    file_record = next((f for f in files if f['id'] == file_id), None)
    
    if not file_record:
        raise HTTPException(status_code=404, detail="Archivo no encontrado")
    
    # Actualizar campos
    if description is not None:
        file_record['description'] = description
    if category is not None:
        file_record['category'] = category
    
    file_record['updated_at'] = datetime.utcnow().isoformat()
    file_record['updated_by'] = current_user.email
    
    await employee.save()
    
    # Registrar auditoría
    await AuditService.log_action(
        action_type=ActionType.FILE_UPDATE,
        description=f"Archivo actualizado: {file_record['filename']}",
        user=current_user,
        request=request,
        resource_type="employee_file",
        resource_id=employee_id,
        resource_name=file_record['filename']
    )
    
    return {"message": "Archivo actualizado exitosamente", "file": file_record}
