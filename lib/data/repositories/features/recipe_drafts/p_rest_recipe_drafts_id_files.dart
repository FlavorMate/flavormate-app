import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flavormate/core/apis/rest/p_dio_private.dart';
import 'package:flavormate/core/extensions/e_list.dart';
import 'package:flavormate/core/riverpod/pageable_state/p_pageable_state.dart';
import 'package:flavormate/data/datasources/features/recipe_draft_controller_api.dart';
import 'package:flavormate/data/models/features/recipe_draft/recipe_draft_file_dto.dart';
import 'package:flavormate/data/models/local/pageable_dto.dart';
import 'package:flavormate/data/models/shared/enums/order_by.dart';
import 'package:flavormate/data/models/shared/enums/order_direction.dart';
import 'package:flavormate/data/models/shared/models/api_response.dart';
import 'package:flavormate/data/repositories/features/recipe_drafts/p_rest_recipe_drafts_id.dart';
import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'p_rest_recipe_drafts_id_files.g.dart';

@riverpod
class PRestRecipeDraftsIdFiles extends _$PRestRecipeDraftsIdFiles {
  /// The number of order changes, to recognize the newest one.
  int _changes = 0;

  /// Completes when the last order change is saved.
  Future<void> _saving = Future.value();

  /// The last saved order while newer ones are being saved.
  PageableDto<RecipeDraftFileDto>? _savedOrder;

  @override
  Future<PageableDto<RecipeDraftFileDto>> build({
    required String recipeDraftId,
    required String pageProviderId,
    int? pageSize,
    OrderBy? orderBy,
    OrderDirection? orderDirection,
  }) async {
    final page = ref.watch(pPageableStateProvider(pageProviderId));

    final dio = ref.watch(pDioPrivateProvider);

    final client = RecipeDraftControllerApi(dio);

    final response = await client.getRecipeDraftsIdFiles(
      recipeDraftId: recipeDraftId,
      page: page,
      pageSize: pageSize,
      orderBy: orderBy,
      orderDirection: orderDirection,
    );

    return response;
  }

  Future<ApiResponse<void>> addImage(XFile file) async {
    final container = ref.container;

    final dio = ref.watch(pDioPrivateProvider);

    final client = RecipeDraftControllerApi(dio);

    final bytes = await file.readAsBytes();

    final multipart = MultipartFile.fromBytes(
      bytes,
      contentType: DioMediaType.parse('application/octet-stream'),
    );

    final response = await client.postRecipeDraftsIdFiles(
      id: recipeDraftId,
      file: multipart,
    );

    // Other pages show the photos with other parameters
    container.invalidate(pRestRecipeDraftsIdFilesProvider);
    container.invalidate(pRestRecipeDraftsIdProvider(recipeDraftId));

    return response;
  }

  /// Shows the new order immediately and saves it in the background. If that fails,
  /// the photos return to the last saved order.
  ///
  /// Expects that all photos are loaded.
  Future<bool> reorder(int oldIndex, int newIndex) async {
    final container = ref.container;

    final current = state.value!;
    _savedOrder ??= current;

    final files = [...current.data].swapItems(oldIndex, newIndex);
    final reordered = PageableDto(metadata: current.metadata, data: files);
    state = AsyncData(reordered);

    // Save one after another, so that the last order wins
    final change = ++_changes;
    final previous = _saving;
    final completer = Completer<void>();
    _saving = completer.future;
    await previous;

    bool saved = false;
    try {
      saved = await container
          .read(pRestRecipeDraftsIdProvider(recipeDraftId).notifier)
          .setForm({'files': files.map((it) => it.id).toList()}, retry: false);
    } finally {
      if (ref.mounted) {
        if (saved) _savedOrder = reordered;

        // Otherwise, a newer change is still being saved
        if (change == _changes) {
          if (!saved) state = AsyncData(_savedOrder!);
          _savedOrder = null;
        }
      }
      completer.complete();
    }

    // Other pages show the photos with other parameters
    if (saved && change == _changes) {
      container.invalidate(pRestRecipeDraftsIdFilesProvider);
    }

    return saved;
  }

  Future<ApiResponse<void>> deleteImage(String id) async {
    final container = ref.container;

    final dio = ref.watch(pDioPrivateProvider);

    final client = RecipeDraftControllerApi(dio);

    // A new order that contains the deleted photo would be rejected
    await _saving;

    final response = await client.deleteRecipeDraftsIdFiles(
      recipeDraftId: recipeDraftId,
      fileId: id,
    );

    // Other pages show the photos with other parameters
    container.invalidate(pRestRecipeDraftsIdFilesProvider);
    container.invalidate(pRestRecipeDraftsIdProvider(recipeDraftId));

    return response;
  }
}
