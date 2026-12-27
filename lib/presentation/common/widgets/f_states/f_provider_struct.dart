import 'package:flavormate/presentation/common/widgets/f_empty_message.dart';
import 'package:flavormate/presentation/common/widgets/f_loading_fade.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_error.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_loading.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

class FProviderStruct<T> extends ConsumerWidget {
  final ProviderListenable<AsyncValue<T>> provider;
  final Widget Function(BuildContext, T) builder;
  final Widget? onLoading;
  final FEmptyMessage onError;

  const FProviderStruct({
    required this.provider,
    required this.builder,
    required this.onError,
    this.onLoading,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(provider);
    return FLoadingFade(
      isLoading: state is AsyncLoading,
      child: switch (state) {
        AsyncData(value: final value) => builder(
          context,
          value,
        ),
        AsyncError() => FError(onError: onError),
        _ => onLoading ?? const FLoading(),
      },
    );
  }
}
