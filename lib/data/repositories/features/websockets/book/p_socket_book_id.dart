import 'dart:async';

import 'package:flavormate/core/apis/web_socket/live_connection.dart';
import 'package:flavormate/core/apis/web_socket/u_web_socket.dart';
import 'package:flavormate/core/auth/providers/p_auth.dart';
import 'package:flavormate/core/auth/providers/p_auth_header.dart';
import 'package:flavormate/core/storage/shared_preferences/providers/p_sp_current_server.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'p_socket_book_id.g.dart';

@riverpod
class PSocketBookId extends _$PSocketBookId {
  static const _root = 'v3/websocket/book';

  /// How long the connection stays open after its last listener is gone.
  ///
  /// A provider drops its listeners while it reloads, so closing the connection right
  /// away would open a new one on every reload.
  static const _closeDelay = Duration(seconds: 30);

  @override
  Stream<String?> build(String id) async* {
    // Since auth in websockets is not supported in web, disable them here
    if (kIsWeb || kIsWasm) {
      return;
    }

    final link = ref.keepAlive();
    Timer? closeTimer;
    ref.onCancel(() => closeTimer = Timer(_closeDelay, link.close));
    ref.onResume(() => closeTimer?.cancel());

    final server = ref.watch(pSPCurrentServerProvider)!;

    // Only connect again after a new login. The connection renews the token itself.
    ref.watch(pAuthProvider.select((it) => it.sessionId));

    final connection = LiveConnection(
      url: UWebSocket.url(server, '$_root/$id'),
      authHeader: ref.read(pAuthHeaderProvider.notifier).authHeader,
    );

    ref.onDispose(() {
      closeTimer?.cancel();
      connection.close();
    });

    connection.connect();

    yield* connection.messages;
  }

  @override
  bool updateShouldNotify(
    AsyncValue<dynamic> previous,
    AsyncValue<dynamic> next,
  ) {
    return true;
  }
}
