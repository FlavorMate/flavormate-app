import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'flow_app.dart';
import 'open_api.dart';
import 'simulated_server.dart';

/// Steps in the recipe editor that several flows need.
extension RecipeSteps on FlowApp {
  Json get draft => server.drafts.single;

  Future<void> openEditor() async {
    await tap(l10n.main_layout__more);
    await tap(l10n.more_page__recipe_editor);
    expect(location, '/recipe-editor');
  }

  Future<void> createDraft() async {
    await openEditor();
    await tap(find.byType(M3EFab));
    sees(l10n.recipe_editor_item_page__common);
  }

  /// Opens a page of the editor, runs [edit] and goes back.
  Future<void> inPage(String tile, Future<void> Function() edit) async {
    await tap(tile);
    await edit();
    await back();
  }

  Future<void> enterCommon(String name, [String? description]) =>
      inPage(l10n.recipe_editor_item_page__common, () async {
        await type(l10n.recipe_editor_item_common_page__name, name);
        if (description != null) {
          await type(
            l10n.recipe_editor_item_common_page__hint__description,
            description,
          );
        }
        await wait();
        await step('Common information');
      });

  Future<void> addPhoto() async {
    photos.next = XFile.fromData(
      SimulatedServer.photo,
      name: 'photo.webp',
      mimeType: 'image/webp',
    );
    await tap(find.byType(M3EFab));
    sees(l10n.recipe_editor_item_files_page__file_add_on_success);
  }

  /// Opens the menu of the photo at [index].
  Future<void> openPhotoMenu(int index) =>
      tap(find.byIcon(Symbols.more_vert_rounded).at(index));

  Future<void> openPreview() async {
    await tap(find.byIcon(Symbols.chevron_right_rounded).last);
  }

  Future<void> publish() => tap(Symbols.upload_rounded);
}
