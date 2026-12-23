import 'dart:async';

import 'package:flavormate/core/auth/providers/p_auth.dart';
import 'package:flavormate/core/storage/shared_preferences/providers/p_sp_current_server.dart';
import 'package:flavormate/core/utils/u_web_socket.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:websocket_universal/websocket_universal.dart';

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
    final auth = ref.watch(pAuthProvider);

    final wsUrl = UWebSocket.url(server, '$_root/$id');

    /// 1. Create webSocket handler:
    final textSocketHandler = IWebSocketHandler<String, String>.createClient(
      wsUrl.toString(),
      SocketSimpleTextProcessor(),
    );

    ref.onDispose(() async {
      closeTimer?.cancel();
      await textSocketHandler.disconnect('manual disconnect');
      textSocketHandler.close();
    });

    /// 3. Connect & send message:
    await textSocketHandler.connect(
      params: .new(headers: {'Authorization': 'Bearer ${auth.accessToken}'}),
    );

    await for (final message in textSocketHandler.incomingMessagesStream) {
      yield message;
    }
  }

  @override
  bool updateShouldNotify(
    AsyncValue<dynamic> previous,
    AsyncValue<dynamic> next,
  ) {
    return true;
  }
}
