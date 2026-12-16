import 'package:equatable/equatable.dart';

/// Pure geographic coordinate (keeps domain free from maplibre_gl/geolocator).
class GeoPoint extends Equatable {
  final double latitude;
  final double longitude;

  const GeoPoint({
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [latitude, longitude];
}
