import 'package:flavormate/core/constants/icon_constants.dart';
import 'package:flavormate/core/extensions/e_build_context.dart';
import 'package:flavormate/data/models/local/common_story/common_story.dart';
import 'package:flavormate/data/repositories/features/stories/p_rest_stories.dart';
import 'package:flavormate/presentation/common/dialogs/f_confirm_dialog.dart';
import 'package:flavormate/presentation/common/mixins/f_progress_mixin.dart';
import 'package:flavormate/presentation/common/widgets/f_app_bar.dart';
import 'package:flavormate/presentation/common/widgets/f_empty_message.dart';
import 'package:flavormate/presentation/common/widgets/f_states/f_provider_page.dart';
import 'package:flavormate/presentation/common/widgets/f_story/f_story.dart';
import 'package:flavormate/presentation/features/stories_item/providers/p_stories_item_page.dart';
import 'package:flavormate/presentation/features/stories_item/widgets/stories_item_action_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class StoriesItemPage extends ConsumerStatefulWidget {
  final String id;

  const StoriesItemPage({required this.id, super.key});

  PStoriesItemPageProvider get provider =>
      pStoriesItemPageProvider(storyId: id);

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _StoriesItemPageState();
}

class _StoriesItemPageState extends ConsumerState<StoriesItemPage>
    with FProgressMixin {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FProviderPage(
      provider: widget.provider,
      appBarBuilder: (_, data) => FAppBar(
        scrollController: _scrollController,
        title: data.story.label,
        actions: [
          Visibility(
            visible: data.isOwner || data.isAdmin,
            child: StoriesItemActionButton(
              isAdmin: data.isAdmin,
              isOwner: data.isOwner,
              isRunning: isRunning('menu'),
              edit: () => edit(),
              delete: () => delete(),
            ),
          ),
        ],
      ),
      builder: (_, data) => FStory(
        controller: _scrollController,
        story: CommonStory.fromStory(data.story),
      ),
      onError: FEmptyMessage(
        title: context.l10n.stories_item_page__on_error,
        icon: IconConstants.errorIcon,
      ),
    );
  }

  void edit() async {
    final response = await runWithProgress(
      'menu',
      () => ref.read(widget.provider.notifier).editStory(),
    );

    if (!mounted || response == null) return;

    if (response.hasError || !response.hasData) {
      context.showErrorSnackBar(
        context.l10n.stories_item_page__edit_on_error,
      );
    } else {
      await context.routes.storyEditorItem(response.data!);
    }
  }

  void delete() async {
    final result = await openConfirmDialog(
      context,
      title: context.l10n.stories_item_page__delete,
    );
    if (result != true || !mounted) return;

    final response = await runWithProgress(
      'menu',
      () => ref.read(widget.provider.notifier).deleteStory(),
    );

    if (!mounted || response == null) return;

    if (response.hasError) {
      context.showErrorSnackBar(
        context.l10n.stories_item_page__delete_failure,
      );
    } else {
      ref.invalidate(pRestStoriesProvider);

      context.routes.home(replace: true);
      context.showTextSnackBar(
        context.l10n.stories_item_page__delete_success,
      );
    }
  }
}
