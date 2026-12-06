import 'dart:convert';

import 'package:http/http.dart' as http;

import 'geo.dart';

/// A routed path between two map coordinates.
class MapRoute {
  final GeoPoint origin;
  final GeoPoint destination;
  final List<GeoPoint> points;
  final double distanceMeters;
  final double durationSeconds;

  /// True when geometry came from a road routing engine (OSRM), false when
  /// falling back to a straight-line estimate offline.
  final bool isRoadRoute;

  const MapRoute({
    required this.origin,
    required this.destination,
    required this.points,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.isRoadRoute,
  });

  String formatDistance() {
    if (distanceMeters < 1000) {
      return '${distanceMeters.round()} m';
    }
    final km = distanceMeters / 1000;
    return '${km.toStringAsFixed(km >= 10 ? 0 : 1)} km';
  }

  String formatDuration({bool isEn = false}) {
    final minutes = (durationSeconds / 60).ceil().clamp(1, 999);
    if (minutes < 60) {
      return isEn ? '$minutes min' : '$minutes phút';
    }
    final hours = minutes ~/ 60;
    final rem = minutes % 60;
    if (rem == 0) {
      return isEn ? '${hours}h' : '$hours giờ';
    }
    return isEn ? '${hours}h ${rem}m' : '$hours giờ $rem phút';
  }
}

/// Fetches real road-following routes from public OSRM (OpenStreetMap routing),
/// with in-memory caching and an instant straight-line fallback when offline.
class RouteService {
  static final RouteService instance = RouteService();

  final http.Client _client;
  final Map<String, MapRoute> _cache = {};

  RouteService({http.Client? client}) : _client = client ?? http.Client();

  String _cacheKey(GeoPoint from, GeoPoint to) =>
      '${from.latitude.toStringAsFixed(4)},${from.longitude.toStringAsFixed(4)}'
      '->${to.latitude.toStringAsFixed(4)},${to.longitude.toStringAsFixed(4)}';

  /// Returns a road route from [from] to [to], or a straight-line fallback if
  /// the routing server cannot be reached.
  Future<MapRoute> fetchRoute(GeoPoint from, GeoPoint to) async {
    final key = _cacheKey(from, to);
    final cached = _cache[key];
    if (cached != null) return cached;

    try {
      final uri = Uri.https(
        'router.project-osrm.org',
        '/route/v1/driving/${from.longitude},${from.latitude};${to.longitude},${to.latitude}',
        const {
          'overview': 'full',
          'geometries': 'geojson',
        },
      );
      final response = await _client
          .get(
            uri,
            headers: const {'User-Agent': 'VnGrocery/1.0 (https://vngrocery.local)'},
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, Object?> && decoded['code'] == 'Ok') {
          final routes = decoded['routes'];
          if (routes is List && routes.isNotEmpty && routes.first is Map) {
            final first = routes.first as Map;
            final distance = (first['distance'] as num?)?.toDouble();
            final duration = (first['duration'] as num?)?.toDouble();
            final geometry = first['geometry'];
            final rawCoords = geometry is Map ? geometry['coordinates'] : null;
            if (distance != null &&
                duration != null &&
                rawCoords is List &&
                rawCoords.length >= 2) {
              final points = <GeoPoint>[];
              for (final item in rawCoords) {
                if (item is List && item.length >= 2) {
                  final lng = (item[0] as num?)?.toDouble();
                  final lat = (item[1] as num?)?.toDouble();
                  if (lat != null && lng != null) {
                    points.add(GeoPoint(lat, lng));
                  }
                }
              }
              if (points.length >= 2) {
                final route = MapRoute(
                  origin: from,
                  destination: to,
                  points: points,
                  distanceMeters: distance,
                  durationSeconds: duration,
                  isRoadRoute: true,
                );
                _cache[key] = route;
                return route;
              }
            }
          }
        }
      }
    } catch (_) {
      // Fall through to straight-line estimate.
    }

    return fallbackRoute(from, to);
  }

  /// Offline straight-line estimate (~24 km/h urban motorbike speed).
  static MapRoute fallbackRoute(GeoPoint from, GeoPoint to) {
    final meters = distanceKm(from, to) * 1000;
    final seconds = (meters / (24000 / 3600)).clamp(60.0, 36000.0);
    return MapRoute(
      origin: from,
      destination: to,
      points: [from, to],
      distanceMeters: meters,
      durationSeconds: seconds,
      isRoadRoute: false,
    );
  }
}
