import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_failure.dart';
import '../../domain/entities/braking_event.dart';
import '../../domain/repositories/braking_repository.dart';
import '../models/braking_event_model.dart';

class SupabaseBrakingRepository implements BrakingRepository {
  static const String _table = 'braking_events';

  final SupabaseClient _client;

  const SupabaseBrakingRepository(this._client);

  @override
  Future<BrakingEvent> saveBrakingEvent(BrakingEvent event) async {
    try {
      final model = BrakingEventModel.fromEntity(event);
      final response = await _client
          .from(_table)
          .insert(model.toInsertJson())
          .select()
          .single();
      return BrakingEventModel.fromJson(response).toEntity();
    } catch (e) {
      throw DataSourceFailure('Error al guardar el evento de frenado: $e');
    }
  }

  @override
  Stream<BrakingEvent> watchDangerousAlerts(String tripId) {
    late final StreamController<BrakingEvent> controller;
    RealtimeChannel? channel;

    controller = StreamController<BrakingEvent>.broadcast(
      onListen: () {
        channel = _client
            .channel('dangerous_braking_alerts_$tripId')
            .onPostgresChanges(
              event: PostgresChangeEvent.insert,
              schema: 'public',
              table: _table,
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'trip_id',
                value: tripId,
              ),
              callback: (payload) {
                try {
                  final event =
                      BrakingEventModel.fromJson(payload.newRecord).toEntity();
                  if (event.isDangerousAlert && !controller.isClosed) {
                    controller.add(event);
                  }
                } catch (e, stack) {
                  if (!controller.isClosed) {
                    controller.addError(
                      DataSourceFailure('Error leyendo alerta de frenado: $e'),
                      stack,
                    );
                  }
                }
              },
            )
            .subscribe();
      },
      onCancel: () async {
        final activeChannel = channel;
        channel = null;
        if (activeChannel != null) {
          await _client.removeChannel(activeChannel);
        }
      },
    );

    return controller.stream;
  }
}
