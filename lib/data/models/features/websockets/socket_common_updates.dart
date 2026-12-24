import 'package:flavormate/data/models/features/websockets/socket_common_type.dart';

/// Tells the lists of recipes, stories and highlights when to load again.
///
/// Each value changes only if its list is affected, so watch a single one with
/// `select`.
class SocketCommonUpdates {
  final Object? recipes;
  final Object? stories;
  final Object? highlights;

  const SocketCommonUpdates({this.recipes, this.stories, this.highlights});

  /// The state at the beginning and after each of the [messages].
  static Stream<SocketCommonUpdates> after(
    Stream<SocketCommonType> messages,
  ) async* {
    var updates = const SocketCommonUpdates();
    yield updates;

    await for (final message in messages) {
      yield updates = updates._add(message);
    }
  }

  SocketCommonUpdates _add(SocketCommonType message) {
    // Different from every earlier value
    final changed = Object();

    return switch (message) {
      // Stories and highlights show recipes and are deleted together with them
      .NewRecipes || .Reconnected => SocketCommonUpdates(
        recipes: changed,
        stories: changed,
        highlights: changed,
      ),
      .NewStories => SocketCommonUpdates(
        recipes: recipes,
        stories: changed,
        highlights: highlights,
      ),
      .NewHighlights => SocketCommonUpdates(
        recipes: recipes,
        stories: stories,
        highlights: changed,
      ),
    };
  }
}
