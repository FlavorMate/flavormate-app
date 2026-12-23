import 'package:dart_mappable/dart_mappable.dart';

part 'socket_common_type.mapper.dart';

@MappableEnum()
enum SocketCommonType {
  NewHighlights,
  NewStories,
  NewRecipes,

  /// Not sent by the server: messages may have been missed, so reload everything
  Reconnected,

  /// Not sent by the server: live updates aren't available
  Empty,
}
