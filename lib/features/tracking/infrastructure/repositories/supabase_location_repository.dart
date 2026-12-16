import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_failure.dart';
import '../../domain/entities/vehicle_position.dart';
import '../../domain/repositories/location_repository.dart';
import '../models/vehicle_position_model.dart';

class SupabaseLocationRepository implements LocationRepository {
  static const String _table = 'vehicle_positions';

  final SupabaseClient _client;

  const SupabaseLocationRepository(this._client);

  @override
  Future<void> savePosition(VehiclePosition position) async {
    try {
      final model = VehiclePositionModel.fromEntity(position);
      await _client.from(_table).insert(model.toInsertJson());
    } catch (e) {
      throw DataSourceFailure('Error al guardar la ubicación: $e');
    }
  }

  @override
  Future<VehiclePosition?> getLatestPosition(String tripId) async {
    try {
      final response = await _client
          .from(_table)
          .select()
          .eq('trip_id', tripId)
          .order('recorded_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response == null) return null;
      return VehiclePositionModel.fromJson(response).toEntity();
    } catch (e) {
      throw DataSourceFailure('Error al obtener la última ubicación: $e');
    }
  }

  @override
  Stream<VehiclePosition> watchLatestPosition(String tripId) {
    return _client
        .from(_table)
        .stream(primaryKey: ['id'])
        .eq('trip_id', tripId)
        .order('recorded_at', ascending: false)
        .limit(1)
        .where((rows) => rows.isNotEmpty)
        .map((rows) => VehiclePositionModel.fromJson(rows.first).toEntity());
  }
}
