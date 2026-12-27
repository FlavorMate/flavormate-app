abstract class UServer {
  /// Removes spaces and slashes at the end, and writes the host in lowercase, so that
  /// every server has only one address.
  static String clean(String input) {
    final trimmed = input.trim().replaceFirst(RegExp(r'/+$'), '');

    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.host.isEmpty) return trimmed;

    return uri.toString();
  }
}
