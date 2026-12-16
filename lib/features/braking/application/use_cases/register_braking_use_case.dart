import '../../../chat/domain/entities/chat_message.dart';
import '../../../chat/domain/entities/message_sender_role.dart';
import '../../../chat/domain/repositories/chat_repository.dart';
import '../../../session/domain/entities/sensor_mode.dart';
import '../../../tracking/domain/entities/geo_point.dart';
import '../../domain/entities/braking_event.dart';
import '../../domain/repositories/braking_repository.dart';
import '../../domain/rules/dangerous_driving_rule.dart';

/// Orchestrates a detected (real or simulated) hard braking event:
/// 1. Evaluates whether it is a second brake within `< 60 s`.
/// 2. Persists the braking event (with position if available).
/// 3. If dangerous, posts a system alert message to the chat.
class RegisterBrakingUseCase {
  final BrakingRepository _brakingRepository;
  final ChatRepository _chatRepository;
  final DangerousDrivingRule _dangerousDrivingRule;

  final List<DateTime> _recentBrakingTimestamps = [];

  RegisterBrakingUseCase({
    required this._brakingRepository,
    required this._chatRepository,
    this._dangerousDrivingRule = const DangerousDrivingRule(),
  });

  Future<BrakingEvent> execute({
    required String tripId,
    required double intensity,
    required SensorMode sensorMode,
    GeoPoint? currentPosition,
    DateTime? occurredAt,
  }) async {
    final now = occurredAt ?? DateTime.now().toUtc();

    final isDangerous = _dangerousDrivingRule.isDangerous(
      previousBrakingTimestamps: _recentBrakingTimestamps,
      currentEventTime: now,
    );

    final event = BrakingEvent(
      tripId: tripId,
      intensity: intensity,
      latitude: currentPosition?.latitude,
      longitude: currentPosition?.longitude,
      sensorMode: sensorMode,
      isDangerousAlert: isDangerous,
      createdAt: now,
    );

    final savedEvent = await _brakingRepository.saveBrakingEvent(event);

    _pruneOldTimestamps(now);
    _recentBrakingTimestamps.add(now);

    if (isDangerous) {
      final modeLabel =
          sensorMode == SensorMode.simulated ? 'Simulado' : 'Real';
      final alertMessage = ChatMessage(
        tripId: tripId,
        senderRole: MessageSenderRole.system,
        content:
            'Alerta de conducción brusca ($modeLabel): se detectaron 2 frenazos en menos de 1 minuto.',
        createdAt: now,
      );
      await _chatRepository.sendMessage(alertMessage);
    }

    return savedEvent;
  }

  /// Clears in-memory braking history when exiting the driver role.
  void reset() {
    _recentBrakingTimestamps.clear();
  }

  void _pruneOldTimestamps(DateTime referenceTime) {
    _recentBrakingTimestamps.removeWhere(
      (ts) => referenceTime.difference(ts) >= _dangerousDrivingRule.window,
    );
  }
}
