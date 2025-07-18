// 🎯 IT Management Module - Update IT Asset Use Case

import 'package:dartz/dartz.dart';
import '../entities/it_asset.dart';
import '../repositories/it_asset_repository.dart';
import '../../core/failure.dart';
import '../../core/usecase.dart';

class UpdateITAssetParams {
  final String id;
  final ITAsset asset;

  const UpdateITAssetParams({
    required this.id,
    required this.asset,
  });
}

class UpdateITAssetUseCase implements UseCase<ITAsset, UpdateITAssetParams> {
  final ITAssetRepository repository;

  UpdateITAssetUseCase(this.repository);

  @override
  Future<Either<ITFailure, ITAsset>> call(UpdateITAssetParams params) async {
    return await repository.updateAsset(params.id, params.asset);
  }
}
