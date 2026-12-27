import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:jwt_decoder/jwt_decoder.dart';

/// A WebSocket that stays connected until [close] is called.
///
/// The server closes a connection when its access token expires, so a new one is
/// opened shortly before that. If a connection is lost, a new one is opened, too.
///
/// Doesn't work in browsers, because they can't send the access token.
class LiveConnection {
  static const _connectTimeout = Duration(seconds: 10);

  /// Finds out if the connection was lost without being closed.
  static const _pingInterval = Duration(seconds: 30);

  /// How long before the token expires the next connection is opened.
  ///
  /// Has to be shorter than the time from which on `PAuthHeader` renews a token.
  static const _renewBefore = Duration(seconds: 45);

  /// Limits renewals if tokens are very short-lived or the clock is wrong.
  static const _minRenewInterval = Duration(seconds: 30);

  static const _maxRetryDelay = Duration(minutes: 1);

  final Uri url;

  /// Returns the `Authorization` header, or null if the user is logged out.
  final Future<String?> Function({bool forceRefresh}) authHeader;

  final _messages = StreamController<String?>();

  WebSocket? _socket;
  Timer? _timer;

  bool _isConnecting = false;
  bool _isClosed = false;

  /// Whether messages may have been lost, because there was no connection.
  bool _missedMessages = false;

  /// Whether the server rejected the last token.
  bool _tokenRejected = false;

  int _failedAttempts = 0;

  LiveConnection({required this.url, required this.authHeader});

  /// The messages of the server.
  ///
  /// `null` means that the connection is back after an interruption. Load the
  /// content again then, because the server doesn't repeat messages.
  Stream<String?> get messages => _messages.stream;

  Future<void> connect() async {
    if (_isConnecting || _isClosed) return;

    _isConnecting = true;
    _timer?.cancel();

    try {
      final header = await authHeader(forceRefresh: _tokenRejected);

      if (_isClosed) return;
      if (header == null) return close();

      final socket = await _open(header);

      if (_isClosed) return unawaited(socket.close());

      _use(socket, header);
    } on WebSocketException catch (e) {
      switch (e.httpStatusCode) {
        // The content is gone or can't be seen anymore
        case HttpStatus.forbidden || HttpStatus.notFound:
          return close();
        // Even a new token was rejected
        case HttpStatus.unauthorized when _tokenRejected:
          return close();
        case final statusCode:
          _tokenRejected = statusCode == HttpStatus.unauthorized;
          _retry();
      }
    } catch (_) {
      _retry();
    } finally {
      _isConnecting = false;
    }
  }

  void close() {
    if (_isClosed) return;

    _isClosed = true;
    _timer?.cancel();
    unawaited(_socket?.close());
    unawaited(_messages.close());
  }

  Future<WebSocket> _open(String header) async {
    final socket = WebSocket.connect(
      url.toString(),
      headers: {HttpHeaders.authorizationHeader: header},
    );

    try {
      return await socket.timeout(_connectTimeout);
    } on TimeoutException {
      socket.then((it) => it.close(), onError: (_) {}).ignore();
      rethrow;
    }
  }

  void _use(WebSocket socket, String header) {
    final previous = _socket;
    final connectedSince = Stopwatch()..start();

    _socket = socket;
    _tokenRejected = false;

    socket.pingInterval = _pingInterval;

    // Also covers the previous connection until it's closed, so that nothing is
    // missed while changing to the new one
    socket.listen(
      (message) {
        if (!_isClosed && message is String) _messages.add(message);
      },
      onError: (_) {},
      onDone: () {
        if (_isClosed || _socket != socket) return;

        // Don't start over if the server closes every connection right away
        if (connectedSince.elapsed > _minRenewInterval) _failedAttempts = 0;

        _socket = null;
        _missedMessages = true;
        _retry();
      },
    );

    unawaited(previous?.close());

    if (_missedMessages) {
      _missedMessages = false;
      _messages.add(null);
    }

    _timer = Timer(_renewIn(header), connect);
  }

  static Duration _renewIn(String header) {
    final token = header.split(' ').last;
    final renewIn = JwtDecoder.getRemainingTime(token) - _renewBefore;

    return renewIn < _minRenewInterval ? _minRenewInterval : renewIn;
  }

  void _retry() {
    // The previous connection may still be open if only the renewal failed
    if (_socket == null) _missedMessages = true;

    final delay = Duration(seconds: 1 << min(_failedAttempts++, 6));

    _timer?.cancel();
    _timer = Timer(delay > _maxRetryDelay ? _maxRetryDelay : delay, connect);
  }
}
