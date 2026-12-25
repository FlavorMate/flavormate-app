import 'package:flavormate/core/apis/rest/p_dio_private.dart';
import 'package:flavormate/core/auth/providers/p_auth_header.dart';
import 'package:flavormate/core/riverpod/pageable_state/p_pageable_state.dart';
import 'package:flavormate/data/datasources/features/admin_controller_api.dart';
import 'package:flavormate/data/models/features/accounts/account_dto.dart';
import 'package:flavormate/data/models/local/pageable_dto.dart';
import 'package:flavormate/data/models/shared/enums/account_role.dart';
import 'package:flavormate/data/models/shared/enums/order_by.dart';
import 'package:flavormate/data/models/shared/enums/order_direction.dart';
import 'package:flavormate/data/models/shared/models/account_create_form.dart';
import 'package:flavormate/data/models/shared/models/api_response.dart';
import 'package:flavormate/data/repositories/features/accounts/p_rest_accounts_self.dart';
import 'package:flavormate/data/repositories/features/books/p_rest_books.dart';
import 'package:flavormate/data/repositories/features/highlights/p_rest_highlights.dart';
import 'package:flavormate/data/repositories/features/recipes/p_rest_recipes.dart';
import 'package:flavormate/data/repositories/features/stories/p_rest_stories.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'p_rest_admin_accounts.g.dart';

@riverpod
class PRestAdminAccounts extends _$PRestAdminAccounts {
  @override
  Future<PageableDto<AccountFullDto>> build({
    required String pageProviderId,
    int? pageSize,
    OrderBy? orderBy,
    OrderDirection? orderDirection,
  }) async {
    final dio = ref.watch(pDioPrivateProvider);

    final page = ref.watch(pPageableStateProvider(pageProviderId));

    final client = AdminControllerApi(dio);

    final response = await client.getAdminAccounts(
      page: page,
      pageSize: pageSize,
      orderBy: orderBy,
      orderDirection: orderDirection,
    );

    return response;
  }

  Future<ApiResponse<void>> createAccount(AccountCreateForm form) async {
    final dio = ref.read(pDioPrivateProvider);

    final client = AdminControllerApi(dio);

    final response = await client.createAccount(form: form);

    if (!response.isUnreachable) ref.invalidateSelf();

    return response;
  }

  Future<ApiResponse<void>> setPassword(
    String accountId,
    String newPassword,
  ) async {
    final dio = ref.read(pDioPrivateProvider);

    final client = AdminControllerApi(dio);

    final response = await client.setAccountPassword(
      id: accountId,
      newPassword: newPassword,
    );

    if (!response.isUnreachable) ref.invalidateSelf();

    return response;
  }

  Future<ApiResponse<void>> setActiveState(
    String accountId, {
    required bool enabled,
  }) async {
    final dio = ref.read(pDioPrivateProvider);

    final client = AdminControllerApi(dio);

    final response = await client.setActiveState(
      id: accountId,
      enabled: enabled,
    );

    if (!response.isUnreachable) ref.invalidateSelf();

    return response;
  }

  /// Gives the account the roles set to true and takes away the others. Stops at the
  /// first error.
  Future<ApiResponse<void>> setRoles(
    String accountId,
    Map<AccountRole, bool> changes,
  ) async {
    assert(changes.isNotEmpty);

    final client = AdminControllerApi(ref.read(pDioPrivateProvider));

    final isCurrent =
        ref.read(pRestAccountsSelfProvider).value?.id == accountId;

    late ApiResponse<void> response;
    for (final MapEntry(key: role, value: assigned) in changes.entries) {
      response = assigned
          ? await client.putRole(id: accountId, role: role)
          : await client.deleteRole(id: accountId, role: role);

      if (response.hasError) break;
    }

    if (response.isUnreachable || !ref.mounted) return response;

    // The access token contains the roles from when it was created
    if (isCurrent) {
      await ref
          .read(pAuthHeaderProvider.notifier)
          .authHeader(forceRefresh: true);

      if (!ref.mounted) return response;
      ref.invalidate(pRestAccountsSelfProvider);
    }

    ref.invalidateSelf();

    return response;
  }

  Future<ApiResponse<void>> deleteAccount(String accountId) async {
    final dio = ref.read(pDioPrivateProvider);

    final client = AdminControllerApi(dio);

    final response = await client.deleteAccount(id: accountId);

    if (!response.isUnreachable) {
      ref.invalidateSelf();

      // Everything that belongs to the account is deleted, too
      ref.invalidate(pRestBooksProvider);
      ref.invalidate(pRestHighlightsProvider);
      ref.invalidate(pRestRecipesProvider);
      ref.invalidate(pRestStoriesProvider);
    }

    return response;
  }
}
