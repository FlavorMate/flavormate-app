import 'package:flavormate/presentation/common/widgets/f_empty_message.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_centered_message.dart';
import 'package:material_ui/material_ui.dart';

class FError extends StatelessWidget {
  final FEmptyMessage onError;

  const FError({super.key, required this.onError});

  @override
  Widget build(BuildContext context) {
    return FCenteredMessage(message: onError);
  }
}
