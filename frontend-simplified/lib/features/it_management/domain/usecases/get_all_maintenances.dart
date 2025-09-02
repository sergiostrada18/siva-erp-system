// 📝 IT Management Module - Get All Maintenances Use Case
// Caso de uso para obtener todos los mantenimientos

import 'package:dartz/dartz.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/it_maintenance.dart';
import '../repositories/it_maintenance_repository.dart';
import '../../core/failure.dart';

/// Caso de uso: Obtener todos los mantenimientos
class GetAllMaintenances implements UseCase<List<ITMaintenance>, NoParams> {
  final ITMaintenanceRepository repository;

  GetAllMaintenances({required this.repository});

  @override
  Future<Either<ITFailure, List<ITMaintenance>>> call(NoParams params) async {
    return await repository.getAllMaintenances();
  }
}
