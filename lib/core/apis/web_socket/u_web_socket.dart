abstract class UWebSocket {
  /// The WebSocket address of [path] on [server], encrypted if the server uses
  /// https.
  static Uri url(String server, String path) {
    final url = Uri.parse('$server/$path');
    return url.replace(scheme: url.isScheme('https') ? 'wss' : 'ws');
  }
}
