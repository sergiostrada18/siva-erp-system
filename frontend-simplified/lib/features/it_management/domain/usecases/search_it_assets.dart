// 🎯 IT Management Module - Search IT Assets Use Case

import 'package:dartz/dartz.dart';
import '../entities/it_asset.dart';
import '../repositories/it_asset_repository.dart';
import '../../core/failure.dart';
import '../../core/usecase.dart';

class SearchITAssetsUseCase implements UseCase<List<ITAsset>, String> {
  final ITAssetRepository repository;

  SearchITAssetsUseCase(this.repository);

  @override
  Future<Either<ITFailure, List<ITAsset>>> call(String params) async {
    return await repository.searchAssets(params);
  }
}
