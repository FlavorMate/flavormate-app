import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/data/models/features/search/search_dto.dart';
import 'package:flavormate/presentation/common/dialogs/f_alert_dialog.dart';
import 'package:flavormate/presentation/common/widgets/f_chip.dart';
import 'package:flavormate/presentation/common/widgets/f_wrap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_3_expressive/foundations/foundations.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class SearchPageFilterDialog extends StatefulWidget {
  final Set<SearchDtoSource> currentFilters;

  const SearchPageFilterDialog({
    super.key,
    required this.currentFilters,
  });

  static Future<Set<SearchDtoSource>?> openDialog(
    BuildContext context, {
    required Set<SearchDtoSource> currentFilters,
  }) async {
    return await openAlertDialog(
      context,
      dialog: SearchPageFilterDialog(currentFilters: currentFilters),
    );
  }

  @override
  State<StatefulWidget> createState() => _SearchPageFilterDialogState();
}

class _SearchPageFilterDialogState extends State<SearchPageFilterDialog> {
  late Set<SearchDtoSource> filters;

  @override
  void initState() {
    filters = widget.currentFilters.toSet();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FAlertDialog(
      title: context.l10n.search_page_dialog__title,
      negativeLabel: context.l10n.btn_close,
      positiveLabel: context.l10n.btn_apply,
      submit: _applyFilters,
      // height: 350,
      child: Column(
        spacing: PADDING,
        mainAxisSize: .min,
        children: [
          FWrap(
            children: [
              for (final source in SearchDtoSource.values)
                _buildChip(context, source),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChip(BuildContext context, SearchDtoSource source) {
    final isSelected = filters.contains(source);
    return FChip.filter(
      leading: M3EShapeContainer(
        kind: source.shape,
        width: 20,
        height: 20,
        color: isSelected
            ? context.colorScheme.onSecondaryContainer
            : context.colorScheme.primary,
        child: isSelected
            ? Icon(
                Symbols.check_rounded,
                size: 14,
                weight: 700,
                color: context.colorScheme.secondaryContainer,
              )
            : const SizedBox.expand(),
      ),
      label: source.getName(context),
      selected: isSelected,
      onPressed: () => _toggleItem(source),
    );
  }

  void _toggleItem(SearchDtoSource val) {
    setState(() {
      if (!filters.remove(val)) {
        filters.add(val);
      }
    });
  }

  void _applyFilters() {
    context.pop(filters);
  }
}
