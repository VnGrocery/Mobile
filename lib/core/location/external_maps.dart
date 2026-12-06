import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'geo.dart';

/// Opens external turn-by-turn navigation (Google Maps on Android/Web, Apple
/// Maps or Google Maps on iOS) to [destination].
Future<bool> openExternalDirections({
  required GeoPoint destination,
  GeoPoint? origin,
  String? label,
}) async {
  if (!destination.isSet) return false;
  final destCoord = '${destination.latitude},${destination.longitude}';
  final queryParams = <String, String>{
    'api': '1',
    'destination': destCoord,
    'travelmode': 'driving',
    if (origin != null && origin.isSet)
      'origin': '${origin.latitude},${origin.longitude}',
  };

  final googleMapsWeb = Uri.https('www.google.com', '/maps/dir/', queryParams);

  // On Android try native geo intent first so Google Maps opens directly even
  // without a browser redirect; fall back to universal HTTPS URL.
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    final encodedLabel = Uri.encodeComponent(label?.trim() ?? '');
    final geoUri = Uri.parse(
      encodedLabel.isNotEmpty
          ? 'geo:$destCoord?q=$destCoord($encodedLabel)'
          : 'geo:$destCoord?q=$destCoord',
    );
    if (await _tryLaunch(geoUri)) return true;
  }

  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
    final appleUri = Uri.https('maps.apple.com', '/', {
      'daddr': destCoord,
      'dirflg': 'd',
      if (origin != null && origin.isSet)
        'saddr': '${origin.latitude},${origin.longitude}',
    });
    if (await _tryLaunch(appleUri)) return true;
  }

  return _tryLaunch(googleMapsWeb);
}

Future<bool> _tryLaunch(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
