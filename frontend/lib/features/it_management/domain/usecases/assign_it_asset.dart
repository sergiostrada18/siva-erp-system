// 🎯 IT Management Module - Assign IT Asset Use Case

import 'package:dartz/dartz.dart';
import '../entities/it_asset.dart';
import '../repositories/it_asset_repository.dart';
import '../../core/failure.dart';
import '../../core/usecase.dart';

class AssignITAssetParams {
  final String assetId;
  final String? employeeId;
  final String? employeeName;
  final String? notes;

  const AssignITAssetParams({
    required this.assetId,
    this.employeeId,
    this.employeeName,
    this.notes,
  });
}

class AssignITAssetUseCase implements UseCase<ITAsset, AssignITAssetParams> {
  final ITAssetRepository repository;

  AssignITAssetUseCase(this.repository);

  @override
  Future<Either<ITFailure, ITAsset>> call(AssignITAssetParams params) async {
    if (params.employeeId != null && params.employeeName != null) {
      // Asignar activo
      return await repository.assignAssetToEmployee(
        params.assetId,
        params.employeeId!,
        params.employeeName!,
      );
    } else {
      // Desasignar activo
      return await repository.unassignAssetFromEmployee(params.assetId);
    }
  }
}
