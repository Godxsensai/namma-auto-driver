import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class RouteResult {
  final List<LatLng> points;
  final double distanceKm;
  final int durationMinutes;

  const RouteResult({
    required this.points,
    required this.distanceKm,
    required this.durationMinutes,
  });
}

class RoutingService {
  /// Fetches a free road-snapped route from the public OSRM server.
  static Future<RouteResult> getRoute(LatLng start, LatLng end) async {
    final url = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/'
      '${start.longitude},${start.latitude};${end.longitude},${end.latitude}'
      '?overview=full&geometries=geojson',
    );

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final routes = data['routes'] as List<dynamic>;
        if (routes.isNotEmpty) {
          final route = routes.first as Map<String, dynamic>;
          final coords = route['geometry']['coordinates'] as List<dynamic>;
          final points = coords
              .map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
              .toList();
          final distanceKm = ((route['distance'] as num).toDouble()) / 1000.0;
          final durationMin = (((route['duration'] as num).toDouble()) / 60.0).ceil();

          return RouteResult(
            points: points,
            distanceKm: double.parse(distanceKm.toStringAsFixed(2)),
            durationMinutes: durationMin < 1 ? 1 : durationMin,
          );
        }
      }
    } catch (_) {}

    const distanceCalc = Distance();
    final meters = distanceCalc.as(LengthUnit.Meter, start, end);
    final km = double.parse((meters / 1000.0).toStringAsFixed(2));
    return RouteResult(
      points: [start, end],
      distanceKm: km,
      durationMinutes: (km * 3).ceil().clamp(1, 90),
    );
  }

  /// Free reverse geocoding via OpenStreetMap Nominatim.
  static Future<String> getAddressFromLatLng(LatLng point) async {
    final url = Uri.parse(
      'https://nominatim.openstreetmap.org/reverse'
      '?format=json&lat=${point.latitude}&lon=${point.longitude}&zoom=16',
    );
    try {
      final response = await http.get(
        url,
        headers: {'User-Agent': 'NammaAutoDriver/1.0 (com.nammaauto.driver)'},
      ).timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final display = data['display_name'] as String?;
        if (display != null && display.isNotEmpty) {
          final parts = display.split(',');
          return parts.take(3).join(',').trim();
        }
      }
    } catch (_) {}
    return '${point.latitude.toStringAsFixed(4)}, ${point.longitude.toStringAsFixed(4)}';
  }
}
