# Add a feature

This page follows the library, a small feature that touches every layer. The code is shortened. The [architecture](architecture.md) page explains how the layers fit together.

## 1. Model

Models are in `lib/data/models` and mirror the server's JSON. [dart_mappable](https://pub.dev/packages/dart_mappable) generates the conversion:

```dart title="lib/data/models/features/books/book_dto.dart"
part 'book_dto.mapper.dart';

@immutable
@MappableClass()
class BookDto with BookDtoMappable {
  final String id;
  final String label;
  final bool visible;

  const BookDto({
    required this.id,
    required this.label,
    required this.visible,
  });
}
```

If the server returns the model in pages, also add its mapper to `PageableDto.fromAPI` in `lib/data/models/local/pageable_dto.dart`. Otherwise loading fails with "Unsupported mapper!".

## 2. API client

Clients are in `lib/data/datasources` and extend `ControllerApi`. Paths start with a constant from `ApiConstants`.

```dart title="lib/data/datasources/features/book_controller_api.dart"
class BookControllerApi extends ControllerApi {
  static const _root = ApiConstants.FeatureBooks;

  const BookControllerApi(super.dio);

  Future<BookDto> getBooksId({required String bookId}) async {
    final response = await get(
      url: '$_root/$bookId',
      mapper: (data) => BookDtoMapper.fromMap(data),
    );

    return response.data!;
  }

  Future<ApiResponse<void>> deleteBooksId({required String id}) async {
    return await delete(url: '$_root/$id', mapper: ControllerApi.nullMapper);
  }
}
```

Return the data itself when loading. When changing something, return the `ApiResponse`, so the page can check `hasError`.

## 3. Provider

Providers are in `lib/data/repositories`. `build()` loads the data. Other methods change it and then invalidate what's out of date.

```dart title="lib/data/repositories/features/books/p_rest_books.dart"
part 'p_rest_books.g.dart';

@riverpod
class PRestBooks extends _$PRestBooks {
  @override
  Future<PageableDto<BookDto>> build({
    required String pageProviderId,
    int? pageSize,
  }) async {
    final dio = ref.watch(pDioPrivateProvider);
    final page = ref.watch(pPageableStateProvider(pageProviderId));

    return BookControllerApi(dio).getBooks(page: page, pageSize: pageSize);
  }

  Future<void> createBook(String label) async {
    final dio = ref.watch(pDioPrivateProvider);

    await BookControllerApi(dio).postBooks(label: label);

    ref.invalidateSelf();
  }
}
```

The class `PRestBooks` becomes `pRestBooksProvider`. Run the generator after every change to a model or provider, or leave it running:

```sh
dart run build_runner watch
```

## 4. Texts

Add every text to `assets/l10n/app_en.arb` and `app_de.arb`, with the page's name in front:

```json
"library_page__on_empty": "You haven't created any books yet.",
```

Run `flutter pub get` and use the text with `context.l10n.library_page__on_empty`. [Translations](translations.md) explains placeholders and plurals.

## 5. Page

Pages are in `lib/presentation/features/<feature>`. Watch the provider and handle its three states: loading, error and data. The [shared widgets](user-interface.md#loading-errors-and-empty-lists) do most of that for you.

If a page needs several providers, combine them in a provider of its own in the feature's `providers` folder. `PRecipesItemPage` is an example.

## 6. Route

[Add the route](architecture.md#add-a-route) in its four places, then open the page with `context.routes`:

```dart
context.routes.libraryItem(book.id);
```

## 7. Optional on the server?

If the server can turn the feature off, add its name to `FeatureType` and a provider to `lib/core/config/features`:

```dart title="lib/core/config/features/p_feature_bring.dart"
@riverpod
class PFeatureBring extends _$PFeatureBring {
  @override
  bool build() {
    final features = ref.watch(pServerFeaturesProvider).requireValue;

    return features.contains(FeatureType.Bring);
  }
}
```

Use it to hide everything that leads to the feature. The features are only loaded after the splash page, so don't use these providers before that.

## Before you open a pull request

- Run `dart format lib test`, `flutter analyze` and the [flow tests](flow-tests.md).
- If one of the [screenshots](screenshots.md) shows the page, update its test case.
- Describe the feature in this documentation.
