// 📋 REF: API_INTEGRATION_GUIDE.md - Frontend Models & ID Mapping
// ⚠️  CRÍTICO: Mapear _id a id, NO usar códigos de entidad para navegación

class ITAsset {
  final String id;
  final String assetCode;
  final String name;
  final String assetType;
  final String status;
  final String location;
  final String? department;
  final String? assignedTo;
  final String manufacturer;
  final String model;
  final DateTime? purchaseDate;
  final DateTime? warrantyExpiry;
  final double? purchasePrice;
  final CameraSpecs? cameraSpecs;
  final ComputerSpecs? computerSpecs;
  final NetworkSpecs? networkSpecs;
  final String? notes;
  final DateTime? lastMaintenance;
  final DateTime? nextMaintenance;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String createdBy;

  ITAsset({
    required this.id,
    required this.assetCode,
    required this.name,
    required this.assetType,
    required this.status,
    required this.location,
    this.department,
    this.assignedTo,
    required this.manufacturer,
    required this.model,
    this.purchaseDate,
    this.warrantyExpiry,
    this.purchasePrice,
    this.cameraSpecs,
    this.computerSpecs,
    this.networkSpecs,
    this.notes,
    this.lastMaintenance,
    this.nextMaintenance,
    required this.createdAt,
    required this.updatedAt,
    required this.createdBy,
  });

  factory ITAsset.fromJson(Map<String, dynamic> json) {
    return ITAsset(
      id: json['id'],
      assetCode: json['asset_code'],
      name: json['name'],
      assetType: json['asset_type'],
      status: json['status'],
      location: json['location'],
      department: json['department'],
      assignedTo: json['assigned_to'],
      manufacturer: json['manufacturer'],
      model: json['model'],
      purchaseDate: json['purchase_date'] != null 
          ? DateTime.parse(json['purchase_date']) 
          : null,
      warrantyExpiry: json['warranty_expiry'] != null 
          ? DateTime.parse(json['warranty_expiry']) 
          : null,
      purchasePrice: json['purchase_price']?.toDouble(),
      cameraSpecs: json['camera_specs'] != null 
          ? CameraSpecs.fromJson(json['camera_specs']) 
          : null,
      computerSpecs: json['computer_specs'] != null 
          ? ComputerSpecs.fromJson(json['computer_specs']) 
          : null,
      networkSpecs: json['network_specs'] != null 
          ? NetworkSpecs.fromJson(json['network_specs']) 
          : null,
      notes: json['notes'],
      lastMaintenance: json['last_maintenance'] != null 
          ? DateTime.parse(json['last_maintenance']) 
          : null,
      nextMaintenance: json['next_maintenance'] != null 
          ? DateTime.parse(json['next_maintenance']) 
          : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      createdBy: json['created_by'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'asset_code': assetCode,
      'name': name,
      'asset_type': assetType,
      'status': status,
      'location': location,
      'department': department,
      'assigned_to': assignedTo,
      'manufacturer': manufacturer,
      'model': model,
      'purchase_date': purchaseDate?.toIso8601String(),
      'warranty_expiry': warrantyExpiry?.toIso8601String(),
      'purchase_price': purchasePrice,
      'camera_specs': cameraSpecs?.toJson(),
      'computer_specs': computerSpecs?.toJson(),
      'network_specs': networkSpecs?.toJson(),
      'notes': notes,
      'last_maintenance': lastMaintenance?.toIso8601String(),
      'next_maintenance': nextMaintenance?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'created_by': createdBy,
    };
  }
}

class CameraSpecs {
  final String cameraType;
  final String? ipAddress;
  final String? dvrIp;
  final String serialNumber;
  final String resolution;
  final bool hasMicrophone;
  final bool hasTwoWayAudio;
  final bool isPtz;
  final String? currentView;
  final DateTime? lastPing;
  final bool pingStatus;

  CameraSpecs({
    required this.cameraType,
    this.ipAddress,
    this.dvrIp,
    required this.serialNumber,
    required this.resolution,
    required this.hasMicrophone,
    required this.hasTwoWayAudio,
    required this.isPtz,
    this.currentView,
    this.lastPing,
    required this.pingStatus,
  });

  factory CameraSpecs.fromJson(Map<String, dynamic> json) {
    return CameraSpecs(
      cameraType: json['camera_type'],
      ipAddress: json['ip_address'],
      dvrIp: json['dvr_ip'],
      serialNumber: json['serial_number'],
      resolution: json['resolution'],
      hasMicrophone: json['has_microphone'] ?? false,
      hasTwoWayAudio: json['has_two_way_audio'] ?? false,
      isPtz: json['is_ptz'] ?? false,
      currentView: json['current_view'],
      lastPing: json['last_ping'] != null 
          ? DateTime.parse(json['last_ping']) 
          : null,
      pingStatus: json['ping_status'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'camera_type': cameraType,
      'ip_address': ipAddress,
      'dvr_ip': dvrIp,
      'serial_number': serialNumber,
      'resolution': resolution,
      'has_microphone': hasMicrophone,
      'has_two_way_audio': hasTwoWayAudio,
      'is_ptz': isPtz,
      'current_view': currentView,
      'last_ping': lastPing?.toIso8601String(),
      'ping_status': pingStatus,
    };
  }
}

class ComputerSpecs {
  final String computerType;
  final String processor;
  final int ramGb;
  final String storageType;
  final int storageGb;
  final String operatingSystem;
  final String? ipAddress;
  final String? macAddress;
  final String serialNumber;
  final DateTime? warrantyExpiry;

  ComputerSpecs({
    required this.computerType,
    required this.processor,
    required this.ramGb,
    required this.storageType,
    required this.storageGb,
    required this.operatingSystem,
    this.ipAddress,
    this.macAddress,
    required this.serialNumber,
    this.warrantyExpiry,
  });

  factory ComputerSpecs.fromJson(Map<String, dynamic> json) {
    return ComputerSpecs(
      computerType: json['computer_type'],
      processor: json['processor'],
      ramGb: json['ram_gb'],
      storageType: json['storage_type'],
      storageGb: json['storage_gb'],
      operatingSystem: json['operating_system'],
      ipAddress: json['ip_address'],
      macAddress: json['mac_address'],
      serialNumber: json['serial_number'],
      warrantyExpiry: json['warranty_expiry'] != null 
          ? DateTime.parse(json['warranty_expiry']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'computer_type': computerType,
      'processor': processor,
      'ram_gb': ramGb,
      'storage_type': storageType,
      'storage_gb': storageGb,
      'operating_system': operatingSystem,
      'ip_address': ipAddress,
      'mac_address': macAddress,
      'serial_number': serialNumber,
      'warranty_expiry': warrantyExpiry?.toIso8601String(),
    };
  }
}

class NetworkSpecs {
  final String deviceType;
  final String model;
  final String serialNumber;
  final String ipAddress;
  final String? macAddress;
  final int? portCount;
  final String? firmwareVersion;
  final String? managementInterface;

  NetworkSpecs({
    required this.deviceType,
    required this.model,
    required this.serialNumber,
    required this.ipAddress,
    this.macAddress,
    this.portCount,
    this.firmwareVersion,
    this.managementInterface,
  });

  factory NetworkSpecs.fromJson(Map<String, dynamic> json) {
    return NetworkSpecs(
      deviceType: json['device_type'],
      model: json['model'],
      serialNumber: json['serial_number'],
      ipAddress: json['ip_address'],
      macAddress: json['mac_address'],
      portCount: json['port_count'],
      firmwareVersion: json['firmware_version'],
      managementInterface: json['management_interface'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'device_type': deviceType,
      'model': model,
      'serial_number': serialNumber,
      'ip_address': ipAddress,
      'mac_address': macAddress,
      'port_count': portCount,
      'firmware_version': firmwareVersion,
      'management_interface': managementInterface,
    };
  }
}
