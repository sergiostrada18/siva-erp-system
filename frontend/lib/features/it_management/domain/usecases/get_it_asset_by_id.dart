// 🎯 IT Management Module - Get IT Asset By ID Use Case

import 'package:dartz/dartz.dart';
import '../entities/it_asset.dart';
import '../repositories/it_asset_repository.dart';
import '../../core/failure.dart';
import '../../core/usecase.dart';

class GetITAssetByIdUseCase implements UseCase<ITAsset?, String> {
  final ITAssetRepository repository;

  GetITAssetByIdUseCase(this.repository);

  @override
  Future<Either<ITFailure, ITAsset?>> call(String params) async {
    return await repository.getAssetById(params);
  }
}
