/// Pure business rule:
/// Two hard brakes within strictly less than [window] (60 seconds)
/// indicate dangerous driving and must alert the supervisor.
class DangerousDrivingRule {
  final Duration window;

  const DangerousDrivingRule({
    this.window = const Duration(seconds: 60),
  });

  /// Returns `true` if there is at least one previous braking timestamp
  /// within `< window` before [currentEventTime].
  bool isDangerous({
    required List<DateTime> previousBrakingTimestamps,
    required DateTime currentEventTime,
  }) {
    for (final previous in previousBrakingTimestamps) {
      final elapsed = currentEventTime.difference(previous);
      if (!elapsed.isNegative && elapsed < window) {
        return true;
      }
    }
    return false;
  }
}
