import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/core/riverpod/save_state/p_save_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class FSaveState extends ConsumerWidget {
  final PSaveStateProvider provider;

  const FSaveState({super.key, required this.provider});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saveState = ref.watch(provider);

    return SizedBox(
      width: 40,
      child: Icon(
        switch (saveState) {
          .saved => Symbols.save_rounded,
          .saving => Symbols.save_clock_rounded,
          .failed => Symbols.sync_problem_rounded,
        },
        color: saveState == .failed
            ? context.colorScheme.error
            : context.colorScheme.onSurface,
      ),
    );
  }
}
