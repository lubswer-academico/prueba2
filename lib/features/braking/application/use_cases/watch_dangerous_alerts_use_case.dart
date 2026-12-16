import '../../domain/entities/braking_event.dart';
import '../../domain/repositories/braking_repository.dart';

class WatchDangerousAlertsUseCase {
  final BrakingRepository _brakingRepository;

  const WatchDangerousAlertsUseCase(this._brakingRepository);

  Stream<BrakingEvent> execute(String tripId) {
    return _brakingRepository.watchDangerousAlerts(tripId);
  }
}
