import 'package:flavormate/presentation/common/widgets/f_empty_message.dart';
import 'package:material_ui/material_ui.dart';

/// Shows [message] in the middle of a page, in place of its content.
///
/// Can be scrolled, for large texts and because [AppBar] would otherwise keep the
/// color it had while the content was scrolled.
class FCenteredMessage extends StatelessWidget {
  final FEmptyMessage message;

  const FCenteredMessage({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(child: SingleChildScrollView(child: message));
  }
}
