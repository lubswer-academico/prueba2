import '../entities/braking_event.dart';

/// Data boundary contract for persisting braking events and observing alerts.
abstract class BrakingRepository {
  Future<BrakingEvent> saveBrakingEvent(BrakingEvent event);

  /// Emits dangerous driving alerts (`isDangerousAlert == true`) in real time.
  Stream<BrakingEvent> watchDangerousAlerts(String tripId);
}
