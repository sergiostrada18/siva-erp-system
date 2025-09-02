// Enums for logistics domain following SOLID principles
// Single Responsibility: Each enum has a single purpose

enum LogisticsAssetType {
  vehicle('vehicle'),
  airConditioning('air_conditioning'),
  boat('boat'),
  weldingMachine('welding_machine'),
  specializedEquipment('specialized_equipment');

  const LogisticsAssetType(this.value);
  final String value;

  String get displayName {
    switch (this) {
      case LogisticsAssetType.vehicle:
        return 'Vehículo';
      case LogisticsAssetType.airConditioning:
        return 'Aire Acondicionado';
      case LogisticsAssetType.boat:
        return 'Embarcación';
      case LogisticsAssetType.weldingMachine:
        return 'Máquina de Soldadura';
      case LogisticsAssetType.specializedEquipment:
        return 'Equipo Especializado';
    }
  }
}

enum LogisticsAssetStatus {
  active('active'),
  maintenance('maintenance'),
  outOfService('out_of_service'),
  repair('repair'),
  available('available'),
  inUse('in_use');

  const LogisticsAssetStatus(this.value);
  final String value;

  String get displayName {
    switch (this) {
      case LogisticsAssetStatus.active:
        return 'Activo';
      case LogisticsAssetStatus.maintenance:
        return 'En Mantenimiento';
      case LogisticsAssetStatus.outOfService:
        return 'Fuera de Servicio';
      case LogisticsAssetStatus.repair:
        return 'En Reparación';
      case LogisticsAssetStatus.available:
        return 'Disponible';
      case LogisticsAssetStatus.inUse:
        return 'En Uso';
    }
  }
}
