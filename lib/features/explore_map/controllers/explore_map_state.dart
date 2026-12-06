import 'package:vngrocery/core/location/geo.dart';
import 'package:vngrocery/core/location/nearby.dart';
import 'package:vngrocery/core/location/route_service.dart';
import 'package:vngrocery/data/models.dart';

/// Where the map is in finding the reader.
enum MapLocationStatus {
  /// Still asking. The map has nowhere honest to point yet.
  locating,

  /// [ExploreMapState.origin] is set.
  located,

  /// Refused or no fix; the map falls back to framing the shops.
  unavailable,
}

class ExploreMapState {
  final List<Shop> shops;
  final String? selectedShopId;

  /// Where the reader is, when they let the app find out.
  final GeoPoint? origin;

  final MapLocationStatus locationStatus;

  /// Optional maximum distance filter in km (`null` shows all shops).
  final double? maxDistanceKm;

  /// Active routed path between [origin] and [selectedShop], if loaded.
  final MapRoute? activeRoute;

  /// True while fetching a road route from OSRM.
  final bool routing;

  /// False uses clean CARTO Voyager street tiles; true switches to OSM Standard.
  final bool useOsmStandard;

  const ExploreMapState({
    this.shops = const [],
    this.selectedShopId,
    this.origin,
    this.locationStatus = MapLocationStatus.locating,
    this.maxDistanceKm,
    this.activeRoute,
    this.routing = false,
    this.useOsmStandard = false,
  });

  /// Shops near the reader, nearest first — the 5 km ring, widening to 20 km
  /// only if that is empty. Unordered when there is no location.
  NearbySelection<Shop> get nearbyShops => selectNearby(
    shops,
    origin: origin,
    locate: (shop) => GeoPoint(shop.latitude, shop.longitude),
  );

  /// All shops ranked nearest-first without dropping shops outside 5 km, so
  /// panning across the city and searching any district always finds them.
  List<Nearby<Shop>> get allRankedShops {
    final currentOrigin = origin;
    if (currentOrigin == null || !currentOrigin.isSet) {
      return [for (final shop in shops) Nearby(shop, null)];
    }

    final located = <Nearby<Shop>>[];
    final unlocated = <Nearby<Shop>>[];
    for (final shop in shops) {
      final point = GeoPoint(shop.latitude, shop.longitude);
      if (!point.isSet) {
        unlocated.add(Nearby(shop, null));
      } else {
        located.add(Nearby(shop, distanceKm(currentOrigin, point)));
      }
    }
    located.sort((a, b) => a.distanceKm!.compareTo(b.distanceKm!));
    return [...located, ...unlocated];
  }

  /// Distance in km from [origin] to [shop], or null if either lacks coords.
  double? distanceToShopKm(Shop shop) {
    final currentOrigin = origin;
    if (currentOrigin == null || !currentOrigin.isSet) return null;
    final point = GeoPoint(shop.latitude, shop.longitude);
    if (!point.isSet) return null;
    return distanceKm(currentOrigin, point);
  }

  /// What the map should be centred on.
  GeoPoint? get center {
    if (origin != null && origin!.isSet) return origin;
    if (locationStatus == MapLocationStatus.locating) return null;
    for (final entry in nearbyShops.items) {
      final point = GeoPoint(entry.item.latitude, entry.item.longitude);
      if (point.isSet) return point;
    }
    return null;
  }

  Shop? get selectedShop {
    final shopId = selectedShopId;
    if (shopId == null) return null;
    return shops.where((shop) => shop.id == shopId).firstOrNull;
  }

  static const _sentinel = Object();

  ExploreMapState copyWith({
    List<Shop>? shops,
    Object? selectedShopId = _sentinel,
    GeoPoint? origin,
    MapLocationStatus? locationStatus,
    Object? maxDistanceKm = _sentinel,
    Object? activeRoute = _sentinel,
    bool? routing,
    bool? useOsmStandard,
  }) {
    return ExploreMapState(
      shops: shops ?? this.shops,
      selectedShopId: identical(selectedShopId, _sentinel)
          ? this.selectedShopId
          : selectedShopId as String?,
      origin: origin ?? this.origin,
      locationStatus: locationStatus ?? this.locationStatus,
      maxDistanceKm: identical(maxDistanceKm, _sentinel)
          ? this.maxDistanceKm
          : maxDistanceKm as double?,
      activeRoute: identical(activeRoute, _sentinel)
          ? this.activeRoute
          : activeRoute as MapRoute?,
      routing: routing ?? this.routing,
      useOsmStandard: useOsmStandard ?? this.useOsmStandard,
    );
  }
}
