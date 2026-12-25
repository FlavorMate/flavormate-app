import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_empty_message.dart';
import 'package:flavormate/presentation/common/widgets/f_loading_fade.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_error.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_loading.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

class FProviderPage<T> extends ConsumerWidget {
  final bool loadingShowAppBar;
  final ProviderListenable<AsyncValue<T>> provider;
  final Widget Function(BuildContext, T) builder;
  final Widget Function(BuildContext, T)? bottomNavigationBarBuilder;
  final Widget? Function(BuildContext, T)? floatingActionButtonBuilder;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final PreferredSizeWidget Function(BuildContext, T)? appBarBuilder;
  final FEmptyMessage onError;

  const FProviderPage({
    required this.provider,
    required this.builder,
    required this.onError,
    this.bottomNavigationBarBuilder,
    this.floatingActionButtonBuilder,
    this.floatingActionButtonLocation,
    this.appBarBuilder,
    this.loadingShowAppBar = true,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(provider);
    final content = state is AsyncData<T> ? state : null;

    // The same scaffold for all states, so that only the content fades in
    return Scaffold(
      appBar: content != null
          ? appBarBuilder?.call(context, content.value)
          : loadingShowAppBar
          ? const FAppBar(title: '', scrollController: null)
          : null,
      body: FLoadingFade(
        isLoading: state is AsyncLoading,
        child: switch (state) {
          AsyncData(value: final value) => SafeArea(
            child: builder(context, value),
          ),
          AsyncError() => FError(onError: onError),
          _ => const FLoading(),
        },
      ),
      bottomNavigationBar: content != null
          ? getBottomNavigationBar(context, content.value)
          : null,
      floatingActionButtonLocation: floatingActionButtonLocation,
      floatingActionButton: content != null
          ? floatingActionButtonBuilder?.call(context, content.value)
          : null,
    );
  }

  Widget? getBottomNavigationBar(BuildContext context, T value) {
    if (bottomNavigationBarBuilder == null) return null;

    return SafeArea(
      minimum: const .only(bottom: PADDING),
      child: bottomNavigationBarBuilder!.call(context, value),
    );
  }
}
