import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vngrocery/core/location/geo.dart';
import 'package:vngrocery/core/location/route_service.dart';

void main() {
  const from = GeoPoint(10.7721, 106.6980);
  const to = GeoPoint(10.7780, 106.6870);

  test('parses OSRM GeoJSON route and caches subsequent lookups', () async {
    var calls = 0;
    final client = MockClient((request) async {
      calls++;
      return http.Response(
        jsonEncode({
          'code': 'Ok',
          'routes': [
            {
              'distance': 2246.4,
              'duration': 157.3,
              'geometry': {
                'type': 'LineString',
                'coordinates': [
                  [106.6980, 10.7721],
                  [106.6930, 10.7750],
                  [106.6870, 10.7780],
                ],
              },
            },
          ],
        }),
        200,
      );
    });

    final service = RouteService(client: client);
    final first = await service.fetchRoute(from, to);
    final second = await service.fetchRoute(from, to);

    expect(calls, 1);
    expect(first.isRoadRoute, isTrue);
    expect(first.points, hasLength(3));
    expect(first.formatDistance(), '2.2 km');
    expect(first.formatDuration(), '3 phút');
    expect(first.formatDuration(isEn: true), '3 min');
    expect(second.distanceMeters, first.distanceMeters);
  });

  test('falls back to straight-line estimate when OSRM fails', () async {
    final client = MockClient((_) async => http.Response('unavailable', 503));
    final service = RouteService(client: client);

    final route = await service.fetchRoute(from, to);

    expect(route.isRoadRoute, isFalse);
    expect(route.points, [from, to]);
    expect(route.distanceMeters, greaterThan(1000));
    expect(route.durationSeconds, greaterThanOrEqualTo(60));
  });
}
