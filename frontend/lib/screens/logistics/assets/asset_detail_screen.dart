import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../features/logistics/presentation/bloc/logistics_asset_bloc.dart';
import '../../../features/logistics/presentation/pages/asset_detail_page.dart';

/// Legacy wrapper for Asset Detail Screen
/// Redirects to the new Clean Architecture implementation
class AssetDetailScreen extends StatelessWidget {
  final String assetId;

  const AssetDetailScreen({Key? key, required this.assetId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Redirect to the new Clean Architecture implementation
    return BlocProvider.value(
      value: context.read<LogisticsAssetBloc>(),
      child: AssetDetailPage(assetId: assetId),
    );
  }
}
