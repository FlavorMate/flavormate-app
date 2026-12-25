import 'package:flavormate/data/models/local/pageable_dto.dart';
import 'package:flavormate/presentation/common/widgets/f_empty_message.dart';
import 'package:flavormate/presentation/common/widgets/f_loading_fade.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_centered_message.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_error.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_loading.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

class FProviderState<T> extends ConsumerWidget {
  final ProviderListenable<AsyncValue<PageableDto<T>>> provider;
  final FEmptyMessage onEmpty;
  final FEmptyMessage onError;
  final Widget child;

  const FProviderState({
    required this.provider,
    required this.onEmpty,
    required this.onError,
    required this.child,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(provider);

    final isLoading = !state.hasError && !state.hasValue && state.isLoading;

    return FLoadingFade(
      isLoading: isLoading,
      child: isLoading
          ? const FLoading()
          : state.hasError
          ? FError(onError: onError)
          : state.value?.data.isEmpty ?? true
          ? FCenteredMessage(message: onEmpty)
          : child,
    );
  }
}
