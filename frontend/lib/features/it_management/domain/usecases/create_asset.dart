// 📝 IT Management Module - Create Asset Use Case
// Caso de uso para crear un nuevo activo IT

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/it_asset.dart';
import '../repositories/it_asset_repository.dart';
import '../../core/failure.dart';

/// Parámetros para crear un activo
class CreateAssetParams extends Equatable {
  final ITAsset asset;

  const CreateAssetParams({required this.asset});

  @override
  List<Object> get props => [asset];
}

/// Caso de uso: Crear un nuevo activo IT
class CreateAsset implements UseCase<ITAsset, CreateAssetParams> {
  final ITAssetRepository repository;

  CreateAsset({required this.repository});

  @override
  Future<Either<ITFailure, ITAsset>> call(CreateAssetParams params) async {
    return await repository.createAsset(params.asset);
  }
}
