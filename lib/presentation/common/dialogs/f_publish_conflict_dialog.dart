import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/presentation/common/widgets/f_text/f_text.dart';
import 'package:go_router/go_router.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

enum FPublishConflictAction { publishAnyway, deleteDraft }

/// Shown if somebody else published changes since the draft was created.
class FPublishConflictDialog extends StatelessWidget {
  const FPublishConflictDialog({super.key});

  /// Returns null if the draft should be kept for now.
  static Future<FPublishConflictAction?> openDialog(BuildContext context) {
    return M3EDialog.show<FPublishConflictAction>(
      context,
      dialog: const FPublishConflictDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return M3EDialog(
      title: context.l10n.f_publish_conflict_dialog__title,
      content: FText(
        context.l10n.f_publish_conflict_dialog__content,
        style: .bodyMedium,
      ),
      actions: [
        M3EButton.text(
          onPressed: () => context.pop(),
          child: Text(context.l10n.btn_cancel),
        ),
        M3EButton.text(
          onPressed: () => context.pop(FPublishConflictAction.deleteDraft),
          child: Text(context.l10n.f_publish_conflict_dialog__delete_draft),
        ),
        M3EButton(
          onPressed: () => context.pop(FPublishConflictAction.publishAnyway),
          child: Text(context.l10n.f_publish_conflict_dialog__publish_anyway),
        ),
      ],
    );
  }
}
