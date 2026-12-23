import 'package:flavormate/core/apis/web_socket/live_connection.dart';
import 'package:flavormate/core/apis/web_socket/u_web_socket.dart';
import 'package:flavormate/core/auth/providers/p_auth.dart';
import 'package:flavormate/core/auth/providers/p_auth_header.dart';
import 'package:flavormate/core/storage/shared_preferences/providers/p_sp_current_server.dart';
import 'package:flavormate/data/models/features/websockets/socket_common_type.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'p_socket_common.g.dart';

@Riverpod(keepAlive: true)
class PSocketCommon extends _$PSocketCommon {
  static const _root = 'v3/websocket/common';

  @override
  Stream<SocketCommonType> build() async* {
    // Since auth in websockets is not supported in web, disable them here
    if (kIsWeb || kIsWasm) {
      yield .Empty;
      return;
    }

    final server = ref.watch(pSPCurrentServerProvider)!;

    // Only connect again after a new login. The connection renews the token itself.
    ref.watch(pAuthProvider.select((it) => it.sessionId));

    final connection = LiveConnection(
      url: UWebSocket.url(server, _root),
      authHeader: ref.read(pAuthHeaderProvider.notifier).authHeader,
    );

    ref.onDispose(connection.close);

    connection.connect();

    await for (final message in connection.messages) {
      final parsedMessage = _parseMessage(message);

      if (parsedMessage == null) continue;

      yield parsedMessage;
    }
  }

  @override
  bool updateShouldNotify(
    AsyncValue<dynamic> previous,
    AsyncValue<dynamic> next,
  ) {
    return true;
  }

  static SocketCommonType? _parseMessage(String? data) {
    if (data == null) return .Reconnected;

    try {
      return SocketCommonTypeMapper.fromValue(data);
    } catch (_) {
      return null;
    }
  }
}
