import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:material_ui/material_ui.dart';

/// Says why something failed, right where it can be tried again.
class FErrorText extends StatelessWidget {
  final String text;

  const FErrorText(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      // Screen readers read it as soon as it appears
      liveRegion: true,
      child: SizedBox(
        width: double.infinity,
        child: Text(text, style: TextStyle(color: context.colorScheme.error)),
      ),
    );
  }
}
