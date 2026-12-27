import 'package:flavormate/core/apis/rest/p_dio_private.dart';
import 'package:flavormate/core/riverpod/pageable_state/p_pageable_state.dart';
import 'package:flavormate/data/datasources/features/book_controller_api.dart';
import 'package:flavormate/data/models/features/books/book_dto.dart';
import 'package:flavormate/data/models/local/pageable_dto.dart';
import 'package:flavormate/data/models/shared/enums/order_by.dart';
import 'package:flavormate/data/models/shared/enums/order_direction.dart';
import 'package:flavormate/data/models/shared/models/api_response.dart';
import 'package:flavormate/data/repositories/features/websockets/book/p_socket_book_id.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'p_rest_books.g.dart';

@riverpod
class PRestBooks extends _$PRestBooks {
  @override
  Future<PageableDto<BookDto>> build({
    required String pageProviderId,
    int? pageSize,
    OrderBy? orderBy,
    OrderDirection? orderDirection,
  }) async {
    final dio = ref.watch(pDioPrivateProvider);

    final page = ref.watch(pPageableStateProvider(pageProviderId));

    final client = BookControllerApi(dio);

    final response = await client.getBooks(
      page: page,
      pageSize: pageSize,
      orderBy: orderBy,
      orderDirection: orderDirection,
    );

    for (final book in response.data) {
      // If book is updated by server, refresh
      ref.watch(pSocketBookIdProvider(book.id));
    }

    return response;
  }

  Future<ApiResponse<void>> createBook(String label) async {
    final dio = ref.watch(pDioPrivateProvider);

    final client = BookControllerApi(dio);

    final response = await client.postBooks(label: label);

    if (!response.isUnreachable) ref.invalidateSelf();

    return response;
  }
}
