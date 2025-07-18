// 🎯 IT Management Module - Delete IT Asset Use Case

import 'package:dartz/dartz.dart';
import '../repositories/it_asset_repository.dart';
import '../../core/failure.dart';
import '../../core/usecase.dart';

class DeleteITAssetUseCase implements UseCase<void, String> {
  final ITAssetRepository repository;

  DeleteITAssetUseCase(this.repository);

  @override
  Future<Either<ITFailure, void>> call(String params) async {
    return await repository.deleteAsset(params);
  }
}
