import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../../../core/config/app_constants.dart';
import '../../../../core/config/app_theme.dart';
import '../../domain/entities/geo_point.dart';
import '../../domain/entities/vehicle_position.dart';

class SupervisorMapWidget extends StatefulWidget {
  final VehiclePosition? vehiclePosition;
  final List<GeoPoint> routePoints;

  const SupervisorMapWidget({
    super.key,
    required this.vehiclePosition,
    required this.routePoints,
  });

  @override
  State<SupervisorMapWidget> createState() => _SupervisorMapWidgetState();
}

class _SupervisorMapWidgetState extends State<SupervisorMapWidget> {
  MapLibreMapController? _controller;
  bool _styleLoaded = false;

  Circle? _deliveryCircle;
  Circle? _vehicleCircle;
  Line? _routeLine;

  LatLng _toLatLng(GeoPoint point) => LatLng(point.latitude, point.longitude);

  @override
  void didUpdateWidget(covariant SupervisorMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_styleLoaded || _controller == null) return;

    if (oldWidget.vehiclePosition != widget.vehiclePosition &&
        widget.vehiclePosition != null) {
      _syncVehicleMarker(widget.vehiclePosition!.point);
    }

    if (oldWidget.routePoints != widget.routePoints) {
      _syncRouteLine(widget.routePoints);
    }
  }

  Future<void> _onStyleLoaded() async {
    _styleLoaded = true;
    await _addDeliveryMarker();

    if (widget.vehiclePosition != null) {
      await _syncVehicleMarker(widget.vehiclePosition!.point);
    }
    if (widget.routePoints.isNotEmpty) {
      await _syncRouteLine(widget.routePoints);
    }
  }

  Future<void> _addDeliveryMarker() async {
    final controller = _controller;
    if (controller == null || _deliveryCircle != null) return;

    _deliveryCircle = await controller.addCircle(
      CircleOptions(
        geometry: _toLatLng(AppConstants.deliveryPoint),
        circleRadius: 10.0,
        circleColor: '#DC2626',
        circleStrokeColor: '#FFFFFF',
        circleStrokeWidth: 3.0,
      ),
    );
  }

  Future<void> _syncVehicleMarker(GeoPoint point) async {
    final controller = _controller;
    if (controller == null) return;

    final target = _toLatLng(point);
    if (_vehicleCircle == null) {
      _vehicleCircle = await controller.addCircle(
        CircleOptions(
          geometry: target,
          circleRadius: 10.0,
          circleColor: '#1E63B5',
          circleStrokeColor: '#FFFFFF',
          circleStrokeWidth: 3.0,
        ),
      );
      await controller.animateCamera(CameraUpdate.newLatLngZoom(target, 14.0));
    } else {
      await controller.updateCircle(
        _vehicleCircle!,
        CircleOptions(geometry: target),
      );
      await controller.animateCamera(CameraUpdate.newLatLng(target));
    }
  }

  Future<void> _syncRouteLine(List<GeoPoint> points) async {
    final controller = _controller;
    if (controller == null) return;

    if (points.length < 2) return;
    final geometry = points.map(_toLatLng).toList();

    if (_routeLine == null) {
      _routeLine = await controller.addLine(
        LineOptions(
          geometry: geometry,
          lineColor: '#1E63B5',
          lineWidth: 4.5,
          lineOpacity: 0.85,
        ),
      );
    } else {
      await controller.updateLine(
        _routeLine!,
        LineOptions(geometry: geometry),
      );
    }
  }

  void _recenterCamera() {
    final controller = _controller;
    if (controller == null) return;
    final target = widget.vehiclePosition?.point ?? AppConstants.deliveryPoint;
    controller.animateCamera(
      CameraUpdate.newLatLngZoom(_toLatLng(target), 14.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final initialTarget =
        widget.vehiclePosition?.point ?? AppConstants.deliveryPoint;

    return Stack(
      children: [
        MapLibreMap(
          styleString: AppConstants.openFreeMapStyleUrl,
          initialCameraPosition: CameraPosition(
            target: _toLatLng(initialTarget),
            zoom: 13.5,
          ),
          onMapCreated: (controller) {
            _controller = controller;
          },
          onStyleLoadedCallback: _onStyleLoaded,
          myLocationEnabled: false,
          compassEnabled: true,
        ),
        Positioned(
          top: 12,
          left: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _LegendItem(color: AppColors.primary, label: 'Vehículo'),
                SizedBox(height: 5),
                _LegendItem(
                  color: AppColors.danger,
                  label: 'Punto de entrega',
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: 12,
          bottom: 12,
          child: FloatingActionButton.small(
            heroTag: 'recenter_map_fab',
            backgroundColor: AppColors.navy,
            foregroundColor: Colors.white,
            onPressed: _recenterCamera,
            tooltip: 'Centrar mapa',
            child: const Icon(Icons.my_location_rounded),
          ),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 1.5),
          ),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
