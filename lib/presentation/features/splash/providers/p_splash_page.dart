import 'package:flavormate/data/models/core/version/version.dart';
import 'package:flavormate/data/repositories/core/server/p_server_compatibility.dart';
import 'package:flavormate/data/repositories/core/server/p_server_features.dart';
import 'package:flavormate/data/repositories/core/server/p_server_version.dart';
import 'package:flavormate/data/repositories/features/units/p_rest_units.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'p_splash_page.g.dart';

/// Loads everything that has to be available before the first page.
@riverpod
class PSplashPage extends _$PSplashPage {
  @override
  Future<VersionComparison> build() async {
    final comparison = await ref.watch(pServerCompatibilityProvider.future);

    // An incompatible server may not know the other requests
    if (comparison == VersionComparison.majorIncompatible) return comparison;

    await ref.watch(pServerFeaturesProvider.future);
    await ref.watch(pRestUnitsProvider(pageSize: -1).future);

    return comparison;
  }

  void retry() {
    // Failed providers keep their error until they are invalidated themselves
    ref.invalidate(pServerVersionProvider);
    ref.invalidate(pServerCompatibilityProvider);
    ref.invalidate(pServerFeaturesProvider);
    ref.invalidate(pRestUnitsProvider);
    ref.invalidateSelf();
  }
}
