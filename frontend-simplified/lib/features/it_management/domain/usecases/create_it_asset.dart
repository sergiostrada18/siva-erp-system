// 🎯 IT Management Module - Create IT Asset Use Case
// Caso de uso para crear un nuevo activo IT

import 'package:dartz/dartz.dart';
import '../entities/it_asset.dart';
import '../repositories/it_asset_repository.dart';
import '../../core/failure.dart';
import '../../core/usecase.dart';

class CreateITAssetUseCase implements UseCase<ITAsset, ITAsset> {
  final ITAssetRepository repository;

  CreateITAssetUseCase(this.repository);

  @override
  Future<Either<ITFailure, ITAsset>> call(ITAsset params) async {
    return await repository.createAsset(params);
  }
}
