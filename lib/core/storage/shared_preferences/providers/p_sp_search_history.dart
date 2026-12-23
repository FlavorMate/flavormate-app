import 'package:flavormate/core/extensions/e_string.dart';
import 'package:flavormate/core/storage/shared_preferences/enums/sp_key.dart';
import 'package:flavormate/core/storage/shared_preferences/providers/p_sp.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'p_sp_search_history.g.dart';

@riverpod
class PSPSearchHistory extends _$PSPSearchHistory {
  static final _key = SPKey.SearchHistory.name;

  static const _maxEntries = 20;

  @override
  List<String> build() {
    final sp = ref.watch(pSPProvider).requireValue;

    return sp.getStringList(_key) ?? [];
  }

  void add(String val) {
    final sp = ref.read(pSPProvider).requireValue;

    final term = val.trimToNull;

    if (term == null) return;

    // The newest search is the last one, also if the term was used before
    final history = [
      ...state.where((it) => it.trim().toLowerCase() != term.toLowerCase()),
      term,
    ];

    if (history.length > _maxEntries) {
      history.removeRange(0, history.length - _maxEntries);
    }

    sp.setStringList(_key, history);

    ref.invalidateSelf();
  }

  void remove(String val) {
    final sp = ref.read(pSPProvider).requireValue;

    state.remove(val);

    sp.setStringList(_key, state);

    ref.invalidateSelf();
  }
}
