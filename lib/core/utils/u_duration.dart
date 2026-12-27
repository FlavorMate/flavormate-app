abstract class UDuration {
  static final _pattern = RegExp(
    r'^([-+])?P(?:([-+]?[0-9,.]*)Y)?(?:([-+]?[0-9,.]*)M)?(?:([-+]?[0-9,.]*)W)?(?:([-+]?[0-9,.]*)D)?(?:T(?:([-+]?[0-9,.]*)H)?(?:([-+]?[0-9,.]*)M)?(?:([-+]?[0-9,.]*)S)?)?$',
  );

  /// Parses an ISO 8601 duration.
  ///
  /// Years and months have no fixed length, so they count as 365 and 30 days.
  static Duration toDuration(String isoString) {
    final match = _pattern.firstMatch(isoString);

    if (match == null) {
      throw ArgumentError('String does not follow correct format');
    }

    double value(int group) =>
        double.tryParse(match[group]?.replaceAll(',', '.') ?? '') ?? 0;

    final days = value(2) * 365 + value(3) * 30 + value(4) * 7 + value(5);
    final hours = days * 24 + value(6);
    final minutes = hours * 60 + value(7);
    final seconds = minutes * 60 + value(8);

    final duration = Duration(
      microseconds: (seconds * Duration.microsecondsPerSecond).round(),
    );

    return match[1] == '-' ? -duration : duration;
  }

  static Duration addDurations(List<Duration?> durations) {
    return durations.nonNulls.fold(Duration.zero, (a, b) => a + b);
  }
}
