import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:vngrocery/core/location/external_maps.dart';
import 'package:vngrocery/core/location/geo.dart';
import 'package:vngrocery/core/location/nearby.dart';
import 'package:vngrocery/core/ui/app_feedback.dart';
import 'package:vngrocery/data/models.dart';
import 'package:vngrocery/features/explore_map/controllers/explore_map_cubit.dart';
import 'package:vngrocery/features/explore_map/controllers/explore_map_state.dart';
import 'package:vngrocery/features/explore_map/widgets/explore_map_components.dart';
import 'package:vngrocery/features/explore_map/widgets/map_skeleton.dart';
import 'package:vngrocery/features/explore_map/widgets/radius_rings.dart';
import 'package:vngrocery/features/explore_map/widgets/route_polyline_layer.dart';
import 'package:vngrocery/features/explore_map/widgets/shop_pin_layer.dart';
import 'package:vngrocery/l10n/app_localizations.dart';
import 'package:vngrocery/theme/app_colors.dart';
import 'package:vngrocery/theme/app_palette.dart';
import 'package:vngrocery/widgets/interactive_map.dart';
import 'package:vngrocery/widgets/map_projection.dart';
import 'package:vngrocery/widgets/osm_tile_map.dart';

class ExploreMapScreen extends StatefulWidget {
  final String? initialShopId;
  final bool showBackButton;
  final double bottomOverlayInset;

  const ExploreMapScreen({
    super.key,
    this.initialShopId,
    this.showBackButton = true,
    this.bottomOverlayInset = 0,
  });

  @override
  State<ExploreMapScreen> createState() => _ExploreMapScreenState();
}

/// Last resort when the reader declined location and no shop has coordinates.
const _fallbackCenter = GeoPoint(10.7769, 106.7009);

/// Vertical offset fraction so focused pins & routes land above the bottom sheet.
const double _sheetCameraOffset = 0.14;

class _ExploreMapScreenState extends State<ExploreMapScreen> {
  late final ExploreMapCubit _mapCubit;
  final _mapController = MapCameraController();
  final _searchController = TextEditingController();
  String _query = '';
  bool _initialFramingDone = false;

  @override
  void initState() {
    super.initState();
    _mapCubit = ExploreMapCubit(initialShopId: widget.initialShopId)
      ..load()
      ..locateReader();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _mapController.dispose();
    _mapCubit.close();
    super.dispose();
  }

  static String _fold(String input) {
    const map = <String, String>{
      'à': 'a', 'á': 'a', 'ạ': 'a', 'ả': 'a', 'ã': 'a',
      'â': 'a', 'ầ': 'a', 'ấ': 'a', 'ậ': 'a', 'ẩ': 'a', 'ẫ': 'a',
      'ă': 'a', 'ằ': 'a', 'ắ': 'a', 'ặ': 'a', 'ẳ': 'a', 'ẵ': 'a',
      'è': 'e', 'é': 'e', 'ẹ': 'e', 'ẻ': 'e', 'ẽ': 'e',
      'ê': 'e', 'ề': 'e', 'ế': 'e', 'ệ': 'e', 'ể': 'e', 'ễ': 'e',
      'ì': 'i', 'í': 'i', 'ị': 'i', 'ỉ': 'i', 'ĩ': 'i',
      'ò': 'o', 'ó': 'o', 'ọ': 'o', 'ỏ': 'o', 'õ': 'o',
      'ô': 'o', 'ồ': 'o', 'ố': 'o', 'ộ': 'o', 'ổ': 'o', 'ỗ': 'o',
      'ơ': 'o', 'ờ': 'o', 'ớ': 'o', 'ợ': 'o', 'ở': 'o', 'ỡ': 'o',
      'ù': 'u', 'ú': 'u', 'ụ': 'u', 'ủ': 'u', 'ũ': 'u',
      'ư': 'u', 'ừ': 'u', 'ứ': 'u', 'ự': 'u', 'ử': 'u', 'ữ': 'u',
      'ỳ': 'y', 'ý': 'y', 'ỵ': 'y', 'ỷ': 'y', 'ỹ': 'y',
      'đ': 'd',
    };
    final lower = input.toLowerCase();
    final buf = StringBuffer();
    for (final rune in lower.runes) {
      final ch = String.fromCharCode(rune);
      buf.write(map[ch] ?? ch);
    }
    return buf.toString();
  }

  List<Nearby<Shop>> _visibleEntries(ExploreMapState state) {
    final ranked = state.allRankedShops;
    final maxKm = state.maxDistanceKm;
    final trimmed = _fold(_query.trim());

    return ranked.where((entry) {
      if (maxKm != null) {
        if (entry.distanceKm == null || entry.distanceKm! > maxKm) {
          return false;
        }
      }
      if (trimmed.isEmpty) return true;
      final shop = entry.item;
      final haystack = _fold(
        '${shop.name} ${shop.address} ${shop.description}',
      );
      return haystack.contains(trimmed);
    }).toList();
  }

  /// Selects [shop], smoothly pans/zooms the map to it, and loads road routing.
  Future<void> _focusShop(Shop shop, {bool fitWithOrigin = false}) async {
    FocusScope.of(context).unfocus();
    _mapCubit.selectShop(shop.id);

    final point = GeoPoint(shop.latitude, shop.longitude);
    final origin = _mapCubit.state.origin;
    if (!point.isSet) {
      final isEn = Localizations.localeOf(context).languageCode == 'en';
      AppFeedback.showSnackBar(
        context,
        isEn
            ? '${shop.name} has not pinned its GPS location yet.'
            : '${shop.name} chưa ghim tọa độ GPS trên bản đồ.',
        icon: Icons.location_off_outlined,
      );
      return;
    }

    if (fitWithOrigin && origin != null && origin.isSet) {
      _mapController.fitPoints(
        [origin, point],
        padding: 56,
        bottomOffsetFraction: _sheetCameraOffset,
        maxZoom: 16.0,
        animate: true,
      );
    } else {
      final currentZoom = _mapController.camera?.zoom ?? 14.0;
      _mapController.moveTo(
        point,
        zoom: currentZoom < 14.2 ? 15.0 : currentZoom,
        animate: true,
        verticalOffsetFraction: _sheetCameraOffset,
      );
    }

    if (origin != null && origin.isSet) {
      final route = await _mapCubit.loadRouteTo(shop);
      if (mounted && fitWithOrigin && route != null && route.points.length >= 2) {
        _mapController.fitPoints(
          route.points,
          padding: 52,
          bottomOffsetFraction: _sheetCameraOffset,
          maxZoom: 16.0,
          animate: true,
        );
      }
    }
  }

  Future<void> _showRouteTo(Shop shop) async {
    final point = GeoPoint(shop.latitude, shop.longitude);
    if (!point.isSet) return;
    final origin = _mapCubit.state.origin;
    if (origin == null || !origin.isSet) {
      // No GPS: still centre cleanly on the shop and prompt external Maps.
      _mapController.moveTo(
        point,
        zoom: 15.5,
        animate: true,
        verticalOffsetFraction: _sheetCameraOffset,
      );
      final isEn = Localizations.localeOf(context).languageCode == 'en';
      AppFeedback.showSnackBar(
        context,
        isEn
            ? 'Turn on GPS for in-app routing, or tap Directions to open Google Maps.'
            : 'Bật GPS để vẽ đường đi trong app, hoặc bấm Chỉ đường để mở Google Maps.',
        icon: Icons.navigation_outlined,
      );
      return;
    }
    await _focusShop(shop, fitWithOrigin: true);
  }

  Future<void> _launchExternalMaps(Shop shop) async {
    final dest = GeoPoint(shop.latitude, shop.longitude);
    final opened = await openExternalDirections(
      destination: dest,
      origin: _mapCubit.state.origin,
      label: shop.name,
    );
    if (!mounted || opened) return;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    AppFeedback.showSnackBar(
      context,
      isEn
          ? 'Could not open an external maps app on this device.'
          : 'Không mở được ứng dụng bản đồ ngoài trên thiết bị này.',
      icon: Icons.error_outline,
    );
  }

  Future<void> _recentreOnReader() async {
    await _mapCubit.locateReader();
    if (!mounted) return;

    final origin = _mapCubit.state.origin;
    if (origin != null && origin.isSet) {
      _mapController.moveTo(
        origin,
        zoom: 14.2,
        animate: true,
        verticalOffsetFraction: _sheetCameraOffset,
      );
      _mapCubit.selectNearestShop();
      final nearest = _mapCubit.state.selectedShop;
      if (nearest != null) {
        _mapCubit.loadRouteTo(nearest);
      }
    } else {
      _fitVisibleShops(_visibleEntries(_mapCubit.state));
    }
  }

  void _fitVisibleShops(List<Nearby<Shop>> entries) {
    final rawPts = <GeoPoint>[
      if (_mapCubit.state.origin case final o? when o.isSet) o,
      for (final e in entries)
        if (GeoPoint(e.item.latitude, e.item.longitude) case final p
            when p.isSet)
          p,
    ];
    if (rawPts.isEmpty) return;

    // Exclude extreme far-away test coordinates (> 30 km from cluster median)
    // when there are at least 3 points so one outlier does not collapse the city.
    var pts = rawPts;
    if (rawPts.length >= 3) {
      final sortedLat = [for (final p in rawPts) p.latitude]..sort();
      final sortedLng = [for (final p in rawPts) p.longitude]..sort();
      final median = GeoPoint(
        sortedLat[sortedLat.length ~/ 2],
        sortedLng[sortedLng.length ~/ 2],
      );
      final cluster = rawPts
          .where((p) => distanceKm(median, p) <= 30)
          .toList();
      if (cluster.length >= 2) {
        pts = cluster;
      }
    }

    _mapController.fitPoints(
      pts,
      padding: 56,
      bottomOffsetFraction: 0.06,
      maxZoom: 15.5,
      animate: true,
    );
  }

  void _handleInitialFraming(ExploreMapState state) {
    if (_initialFramingDone) return;
    if (state.locationStatus == MapLocationStatus.locating) return;

    final initialId = widget.initialShopId;
    if (initialId != null && initialId.isNotEmpty) {
      final target = state.shops.where((s) => s.id == initialId).firstOrNull;
      if (target != null) {
        _initialFramingDone = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _focusShop(target, fitWithOrigin: true);
        });
        return;
      }
    }

    if (state.shops.isEmpty) return;
    _initialFramingDone = true;

    // Frame the reader + nearest shops cleanly (or all located shops if no GPS).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ranked = state.allRankedShops;
      final origin = state.origin;
      if (origin != null && origin.isSet) {
        final nearbyPts = <GeoPoint>[
          origin,
          for (final entry in ranked.take(5))
            if (GeoPoint(entry.item.latitude, entry.item.longitude) case final p
                when p.isSet && (entry.distanceKm ?? 999) <= 15)
              p,
        ];
        if (nearbyPts.length >= 2) {
          _mapController.fitPoints(
            nearbyPts,
            padding: 52,
            bottomOffsetFraction: _sheetCameraOffset,
            maxZoom: 14.5,
            animate: false,
          );
        } else {
          _mapController.moveTo(
            origin,
            zoom: 13.5,
            animate: false,
            verticalOffsetFraction: _sheetCameraOffset,
          );
        }
        final first = ranked.firstOrNull?.item;
        if (first != null && state.selectedShopId == null) {
          _mapCubit.selectShop(first.id);
          _mapCubit.loadRouteTo(first);
        }
      } else {
        _fitVisibleShops(ranked);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _mapCubit,
      child: BlocConsumer<ExploreMapCubit, ExploreMapState>(
        listener: (context, state) => _handleInitialFraming(state),
        builder: (context, state) {
          _handleInitialFraming(state);
          final entries = _visibleEntries(state);
          final shops = [for (final e in entries) e.item];
          final selectedShop = shops.any((s) => s.id == state.selectedShopId)
              ? state.selectedShop
              : (shops.isNotEmpty ? shops.first : null);
          final selectedShopId = selectedShop?.id;
          final origin = state.origin;
          final center = state.center ?? _fallbackCenter;
          final tileConfig = state.useOsmStandard
              ? OsmTileProviderConfig.satellite
              : OsmTileProviderConfig.openStreetMap;
          final showRoute =
              state.activeRoute != null &&
              selectedShop != null &&
              state.activeRoute!.destination ==
                  GeoPoint(selectedShop.latitude, selectedShop.longitude);

          return Scaffold(
            body: Stack(
              children: [
                Positioned.fill(
                  child: state.locationStatus == MapLocationStatus.locating
                      ? const MapSkeleton()
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            final viewport = Size(
                              constraints.maxWidth,
                              constraints.maxHeight,
                            );
                            final initialPoints = <GeoPoint>[
                              if (origin != null && origin.isSet) origin,
                              for (final shop in shops.take(6))
                                GeoPoint(shop.latitude, shop.longitude),
                            ];
                            final camera = MapCamera(
                              center: center,
                              zoom: MapProjection.zoomToFit(
                                center: center,
                                points: initialPoints,
                                viewport: viewport,
                                maxZoom: 14.5,
                              ),
                            );

                            return InteractiveMap(
                              initialCamera: camera,
                              controller: _mapController,
                              providerConfig: tileConfig,
                              onTap: (_) => FocusScope.of(context).unfocus(),
                              overlayBuilder: (context, projection) => Stack(
                                children: [
                                  if (origin != null)
                                    Positioned.fill(
                                      child: RadiusRings(
                                        center: origin,
                                        projection: projection,
                                      ),
                                    ),
                                  if (showRoute)
                                    Positioned.fill(
                                      child: RoutePolylineLayer(
                                        route: state.activeRoute!,
                                        projection: projection,
                                      ),
                                    ),
                                  Positioned.fill(
                                    child: ShopPinLayer(
                                      shops: shops,
                                      selectedShopId: selectedShopId,
                                      onSelect: (shop) => _focusShop(shop),
                                      projection: projection,
                                      readerAt: origin,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  top: MediaQuery.paddingOf(context).top + 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExploreSearchShell(
                        showBackButton: widget.showBackButton,
                        onBack: () => Navigator.pop(context),
                        controller: _searchController,
                        onChanged: (value) => setState(() => _query = value),
                        onSubmitted: (_) {
                          FocusScope.of(context).unfocus();
                          final matched = _visibleEntries(state);
                          if (matched.length == 1) {
                            _focusShop(matched.first.item);
                          } else if (matched.isNotEmpty) {
                            _fitVisibleShops(matched);
                          }
                        },
                        onClear: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
                      const SizedBox(height: 8),
                      MapDistanceFilterRow(
                        selectedMaxKm: state.maxDistanceKm,
                        totalCount: state.shops.length,
                        hasLocation: origin != null && origin.isSet,
                        onSelect: (km) {
                          _mapCubit.setDistanceFilter(km);
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (!mounted) return;
                            _fitVisibleShops(_visibleEntries(_mapCubit.state));
                          });
                        },
                      ),
                      if (state.locationStatus ==
                          MapLocationStatus.unavailable) ...[
                        const SizedBox(height: 8),
                        _LocationNotice(
                          message: AppLocalizations.of(
                            context,
                          ).mapLocationUnavailable,
                        ),
                      ],
                    ],
                  ),
                ),
                Positioned(
                  right: 14,
                  bottom: MediaQuery.sizeOf(context).height * 0.30,
                  child: MapActionRail(
                    onZoomIn: () => _mapController.zoomIn(animate: true),
                    onZoomOut: () => _mapController.zoomOut(animate: true),
                    onFitAll: () => _fitVisibleShops(entries),
                    onToggleStyle: _mapCubit.toggleMapStyle,
                    onLocate: _recentreOnReader,
                    locating:
                        state.locationStatus == MapLocationStatus.locating,
                    useOsmStandard: state.useOsmStandard,
                  ),
                ),
                DraggableScrollableSheet(
                  initialChildSize: 0.27,
                  minChildSize: 0.17,
                  maxChildSize: 0.62,
                  builder: (context, controller) {
                    return ExploreMapBottomSheet(
                      controller: controller,
                      entries: entries,
                      selectedShopId: selectedShopId,
                      onSelectShop: (shop) => _focusShop(shop),
                      selectedShop: selectedShop,
                      activeRoute: showRoute ? state.activeRoute : null,
                      routing: state.routing,
                      onRouteTap: selectedShop == null
                          ? null
                          : () => _showRouteTo(selectedShop),
                      onOpenExternalMaps: selectedShop == null
                          ? null
                          : () => _launchExternalMaps(selectedShop),
                      locating:
                          state.locationStatus == MapLocationStatus.locating,
                      outsideRange: false,
                      bottomContentInset: widget.bottomOverlayInset,
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LocationNotice extends StatelessWidget {
  final String message;

  const _LocationNotice({required this.message});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.palette.elevatedCard,
      borderRadius: BorderRadius.circular(12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            const Icon(
              Icons.location_off_outlined,
              size: 16,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(message, style: const TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}
