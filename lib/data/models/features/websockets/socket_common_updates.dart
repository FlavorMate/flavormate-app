import 'package:flavormate/data/models/features/websockets/socket_common_type.dart';

/// Tells the lists of recipes, stories and highlights and the ratings when to load again.
///
/// Each value changes only if its content is affected, so watch a single one with
/// `select`.
class SocketCommonUpdates {
  final Object? recipes;
  final Object? stories;
  final Object? highlights;
  final Object? ratings;

  const SocketCommonUpdates({
    this.recipes,
    this.stories,
    this.highlights,
    this.ratings,
  });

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
      .NewRecipes => SocketCommonUpdates(
        recipes: changed,
        stories: changed,
        highlights: changed,
        ratings: ratings,
      ),
      .NewStories => SocketCommonUpdates(
        recipes: recipes,
        stories: changed,
        highlights: highlights,
        ratings: ratings,
      ),
      .NewHighlights => SocketCommonUpdates(
        recipes: recipes,
        stories: stories,
        highlights: changed,
        ratings: ratings,
      ),
      .NewRatings => SocketCommonUpdates(
        recipes: recipes,
        stories: stories,
        highlights: highlights,
        ratings: changed,
      ),
      .Reconnected => SocketCommonUpdates(
        recipes: changed,
        stories: changed,
        highlights: changed,
        ratings: changed,
      ),
    };
  }
}
