// 📝 IT Management Module - Get All Assets Use Case
// Caso de uso para obtener todos los activos IT

import 'package:dartz/dartz.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/it_asset.dart';
import '../repositories/it_asset_repository.dart';
import '../../core/failure.dart';

/// Caso de uso: Obtener todos los activos IT
class GetAllAssets implements UseCase<List<ITAsset>, NoParams> {
  final ITAssetRepository repository;

  GetAllAssets({required this.repository});

  @override
  Future<Either<ITFailure, List<ITAsset>>> call(NoParams params) async {
    return await repository.getAllAssets();
  }
}
