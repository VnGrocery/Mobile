import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:vngrocery/core/bloc/close_safe_emit.dart';
import 'package:vngrocery/core/location/geo.dart';
import 'package:vngrocery/core/location/location_service.dart';
import 'package:vngrocery/core/location/route_service.dart';
import 'package:vngrocery/data/models.dart';
import 'package:vngrocery/data/repositories.dart';
import 'explore_map_state.dart';

class ExploreMapCubit extends Cubit<ExploreMapState> with CloseSafeEmit {
  final AppRepositories _repositories;
  final LocationService _location;
  final RouteService _routes;
  int _routeSeq = 0;

  ExploreMapCubit({
    String? initialShopId,
    AppRepositories? repositories,
    LocationService? location,
    RouteService? routes,
  }) : _repositories = repositories ?? AppRepositories.instance,
       _location = location ?? LocationService.instance,
       _routes = routes ?? RouteService.instance,
       super(ExploreMapState(selectedShopId: initialShopId));

  /// Finds the reader so the map can open where they are.
  Future<void> locateReader() async {
    emit(state.copyWith(locationStatus: MapLocationStatus.locating));

    final (location, _) = await _location.current();
    if (location == null) {
      emit(state.copyWith(locationStatus: MapLocationStatus.unavailable));
      return;
    }

    emit(
      state.copyWith(
        origin: location.point,
        locationStatus: MapLocationStatus.located,
      ),
    );
    await load();
  }

  Future<void> load() async {
    emit(state.copyWith(shops: _repositories.shops.all()));
    try {
      final shops = await _repositories.shops.refresh(near: state.origin);
      emit(state.copyWith(shops: shops));
    } catch (_) {}
  }

  void selectShop(String shopId) {
    final changed = state.selectedShopId != shopId;
    emit(
      state.copyWith(
        selectedShopId: shopId,
        activeRoute: changed ? null : state.activeRoute,
        routing: changed ? false : state.routing,
      ),
    );
  }

  void setDistanceFilter(double? maxKm) {
    emit(state.copyWith(maxDistanceKm: maxKm));
  }

  void toggleMapStyle() {
    emit(state.copyWith(useOsmStandard: !state.useOsmStandard));
  }

  void clearRoute() {
    _routeSeq++;
    emit(state.copyWith(activeRoute: null, routing: false));
  }

  /// Fetches a road route from the reader's GPS to [shop].
  Future<MapRoute?> loadRouteTo(Shop shop) async {
    final origin = state.origin;
    final dest = GeoPoint(shop.latitude, shop.longitude);
    if (origin == null || !origin.isSet || !dest.isSet) {
      clearRoute();
      return null;
    }

    final seq = ++_routeSeq;
    emit(state.copyWith(routing: true));
    final route = await _routes.fetchRoute(origin, dest);
    if (seq != _routeSeq || isClosed) return null;
    emit(state.copyWith(activeRoute: route, routing: false));
    return route;
  }

  /// Selects the shop closest to the reader.
  void selectNearestShop() {
    final nearest = state.nearbyShops.items.firstOrNull;
    if (nearest == null) return;
    selectShop(nearest.item.id);
  }
}
