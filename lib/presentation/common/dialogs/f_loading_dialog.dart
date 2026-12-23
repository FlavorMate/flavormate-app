import 'package:flavormate/core/constants/constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/presentation/common/widgets/f_card.dart';
import 'package:flavormate/presentation/common/widgets/f_text/f_text.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

class FLoadingDialog extends StatelessWidget {
  final bool hint;

  /// Shows a button to cancel if set.
  final VoidCallback? onCancel;

  const FLoadingDialog({super.key, this.hint = false, this.onCancel});

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: Colors.black.withAlpha(50),
      child: Center(
        child: SizedBox(
          height: 200,
          width: 350,
          child: FCard(
            child: Column(
              spacing: PADDING,
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const M3ELoadingIndicator(),
                if (hint)
                  FText(
                    context.l10n.f_loading_dialog__loading_hint,
                    style: FTextStyle.bodyMedium,
                    textAlign: .center,
                  ),
                if (onCancel != null)
                  M3EButton.text(
                    onPressed: onCancel,
                    child: Text(context.l10n.btn_cancel),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
