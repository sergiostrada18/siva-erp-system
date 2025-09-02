// 🎯 IT Management Module - Get IT Assets Use Case

import 'package:dartz/dartz.dart';
import '../entities/it_asset.dart';
import '../repositories/it_asset_repository.dart';
import '../../core/failure.dart';
import '../../core/usecase.dart';

class GetITAssetsUseCase implements UseCase<List<ITAsset>, NoParams> {
  final ITAssetRepository repository;

  GetITAssetsUseCase(this.repository);

  @override
  Future<Either<ITFailure, List<ITAsset>>> call(NoParams params) async {
    return await repository.getAllAssets();
  }
}
