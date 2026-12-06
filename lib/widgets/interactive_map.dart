import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:vngrocery/core/location/geo.dart';
import 'package:vngrocery/widgets/map_projection.dart';
import 'package:vngrocery/widgets/osm_tile_map.dart';

/// What part of the world the map is looking at.
@immutable
class MapCamera {
  final GeoPoint center;
  final double zoom;

  const MapCamera({required this.center, required this.zoom});

  MapCamera copyWith({GeoPoint? center, double? zoom}) =>
      MapCamera(center: center ?? this.center, zoom: zoom ?? this.zoom);

  @override
  bool operator ==(Object other) =>
      other is MapCamera && other.center == center && other.zoom == zoom;

  @override
  int get hashCode => Object.hash(center, zoom);

  /// The camera after a drag or pinch, keeping the place that was under the
  /// fingers under them.
  static MapCamera transformed({
    required MapCamera start,
    required Size viewport,
    required Offset focalStart,
    required Offset focalNow,
    double scale = 1,
    double minZoom = 3,
    double maxZoom = 18,
  }) {
    if (viewport.isEmpty) return start;

    final zoom = (start.zoom + _log2(scale)).clamp(minZoom, maxZoom);

    final before = MapProjection(
      center: start.center,
      zoom: start.zoom,
      viewport: viewport,
    );
    final anchor = before.unproject(focalStart);

    final after = MapProjection(
      center: start.center,
      zoom: zoom,
      viewport: viewport,
    );
    final drift = after.project(anchor) - focalNow;
    final center = after.unproject(
      Offset(viewport.width / 2, viewport.height / 2) + drift,
    );

    return MapCamera(center: _clampLatitude(center), zoom: zoom);
  }

  static GeoPoint _clampLatitude(GeoPoint point) => GeoPoint(
    point.latitude.clamp(MapProjection.minLatitude, MapProjection.maxLatitude),
    point.longitude,
  );

  static double _log2(double value) =>
      value <= 0 ? 0 : math.log(value) / math.ln2;
}

class _CameraCommand {
  final GeoPoint? center;
  final double? zoom;
  final double? zoomDelta;
  final List<GeoPoint>? fitPoints;
  final double fitPadding;
  final double fitMaxZoom;
  final double verticalOffsetFraction;
  final bool animate;

  const _CameraCommand({
    this.center,
    this.zoom,
    this.zoomDelta,
    this.fitPoints,
    this.fitPadding = 64,
    this.fitMaxZoom = 16.5,
    this.verticalOffsetFraction = 0,
    this.animate = false,
  });
}

/// Commands the map to move, zoom, or frame a set of coordinates.
class MapCameraController extends ChangeNotifier {
  _CameraCommand? _pending;
  MapCamera? _camera;

  /// Latest live camera reported by the attached [InteractiveMap].
  MapCamera? get camera => _camera;

  void _syncCamera(MapCamera value) {
    _camera = value;
  }

  /// Centres the map on [center], keeping the current zoom unless [zoom] says
  /// otherwise. [verticalOffsetFraction] > 0 shifts the visual target upward so
  /// pins sit cleanly above a bottom sheet.
  void moveTo(
    GeoPoint center, {
    double? zoom,
    bool animate = false,
    double verticalOffsetFraction = 0,
  }) {
    _pending = _CameraCommand(
      center: center,
      zoom: zoom,
      verticalOffsetFraction: verticalOffsetFraction,
      animate: animate,
    );
    notifyListeners();
  }

  /// Adjusts zoom around the current centre by [delta] levels.
  void zoomBy(double delta, {bool animate = false}) {
    _pending = _CameraCommand(zoomDelta: delta, animate: animate);
    notifyListeners();
  }

  void zoomIn({bool animate = true}) => zoomBy(1, animate: animate);

  void zoomOut({bool animate = true}) => zoomBy(-1, animate: animate);

  /// Frames all located [points] comfortably inside the current viewport.
  void fitPoints(
    List<GeoPoint> points, {
    double padding = 64,
    double bottomOffsetFraction = 0,
    double maxZoom = 16.5,
    bool animate = true,
  }) {
    final located = points.where((p) => p.isSet).toList();
    if (located.isEmpty) return;
    _pending = _CameraCommand(
      fitPoints: located,
      fitPadding: padding,
      fitMaxZoom: maxZoom,
      verticalOffsetFraction: bottomOffsetFraction,
      animate: animate,
    );
    notifyListeners();
  }

  _CameraCommand? _takeCommand() {
    final cmd = _pending;
    _pending = null;
    return cmd;
  }
}

/// A map the reader can drag, pinch, double-tap, zoom, and command smoothly.
class InteractiveMap extends StatefulWidget {
  final MapCamera initialCamera;

  /// Moves or zooms the map from outside — locate button, shop tap, +/- buttons.
  final MapCameraController? controller;

  /// Tile style configuration (defaults to OpenStreetMap).
  final OsmTileProviderConfig providerConfig;

  /// Draws whatever sits on top of the tiles — route, rings, pins.
  final Widget Function(BuildContext context, MapProjection projection)
  overlayBuilder;

  /// Reported after every gesture or controller move.
  final ValueChanged<MapCamera>? onCameraChanged;

  /// Fired when the reader taps empty space on the map.
  final ValueChanged<GeoPoint>? onTap;

  /// False renders the same view but ignores gestures (used by static previews).
  final bool interactive;

  final double minZoom;
  final double maxZoom;

  const InteractiveMap({
    super.key,
    required this.initialCamera,
    required this.overlayBuilder,
    this.controller,
    this.providerConfig = OsmTileProviderConfig.openStreetMap,
    this.onCameraChanged,
    this.onTap,
    this.interactive = true,
    this.minZoom = 3,
    this.maxZoom = 18,
  });

  @override
  State<InteractiveMap> createState() => _InteractiveMapState();
}

class _InteractiveMapState extends State<InteractiveMap>
    with SingleTickerProviderStateMixin {
  late MapCamera _camera = widget.initialCamera;
  late final AnimationController _animController;

  MapCamera? _animFrom;
  MapCamera? _animTo;
  MapCamera? _gestureStart;
  Offset _gestureStartFocal = Offset.zero;
  Size _viewport = Size.zero;
  bool _hasInteracted = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    )..addListener(_onAnimateTick);
    widget.controller?._syncCamera(_camera);
    widget.controller?.addListener(_onCommand);
  }

  @override
  void dispose() {
    _animController
      ..removeListener(_onAnimateTick)
      ..dispose();
    widget.controller?.removeListener(_onCommand);
    super.dispose();
  }

  void _onAnimateTick() {
    final from = _animFrom;
    final to = _animTo;
    if (from == null || to == null || !mounted) return;
    final t = Curves.easeOutCubic.transform(_animController.value);
    final next = MapCamera(
      center: GeoPoint(
        from.center.latitude + (to.center.latitude - from.center.latitude) * t,
        from.center.longitude +
            (to.center.longitude - from.center.longitude) * t,
      ),
      zoom: from.zoom + (to.zoom - from.zoom) * t,
    );
    _applyCamera(next);
  }

  void _cancelAnimation() {
    if (_animController.isAnimating) {
      _animController.stop();
    }
    _animFrom = null;
    _animTo = null;
  }

  void _onCommand() {
    final cmd = widget.controller?._takeCommand();
    if (cmd == null || !mounted) return;
    _hasInteracted = true;

    MapCamera? resolved;
    if (cmd.fitPoints != null && cmd.fitPoints!.isNotEmpty) {
      resolved = _resolveFitPoints(
        cmd.fitPoints!,
        padding: cmd.fitPadding,
        maxZoom: cmd.fitMaxZoom,
        verticalOffsetFraction: cmd.verticalOffsetFraction,
      );
    } else if (cmd.zoomDelta != null) {
      final nextZoom = (_camera.zoom + cmd.zoomDelta!).clamp(
        widget.minZoom,
        widget.maxZoom,
      );
      resolved = MapCamera(center: _camera.center, zoom: nextZoom);
    } else if (cmd.center != null) {
      final nextZoom = (cmd.zoom ?? _camera.zoom).clamp(
        widget.minZoom,
        widget.maxZoom,
      );
      final targetCenter = _shiftCenter(
        cmd.center!,
        nextZoom,
        cmd.verticalOffsetFraction,
      );
      resolved = MapCamera(center: targetCenter, zoom: nextZoom);
    }

    if (resolved == null) return;
    if (cmd.animate) {
      _animateTo(resolved);
    } else {
      _cancelAnimation();
      _applyCamera(resolved);
    }
  }

  GeoPoint _shiftCenter(GeoPoint target, double zoom, double offsetFraction) {
    if (offsetFraction == 0 || _viewport.isEmpty) {
      return MapCamera._clampLatitude(target);
    }
    final proj = MapProjection(center: target, zoom: zoom, viewport: _viewport);
    final shifted = proj.unproject(
      Offset(_viewport.width / 2, _viewport.height * (0.5 + offsetFraction)),
    );
    return MapCamera._clampLatitude(shifted);
  }

  MapCamera _resolveFitPoints(
    List<GeoPoint> points, {
    required double padding,
    required double maxZoom,
    required double verticalOffsetFraction,
  }) {
    if (points.length == 1) {
      final zoom = math.min(maxZoom, 15.5).clamp(widget.minZoom, widget.maxZoom);
      return MapCamera(
        center: _shiftCenter(points.first, zoom, verticalOffsetFraction),
        zoom: zoom,
      );
    }

    var minLat = points.first.latitude;
    var maxLat = points.first.latitude;
    var minLng = points.first.longitude;
    var maxLng = points.first.longitude;
    for (final p in points) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }

    final mid = GeoPoint((minLat + maxLat) / 2, (minLng + maxLng) / 2);
    final usableHeight = _viewport.isEmpty
        ? 400.0
        : math.max(120.0, _viewport.height * (1 - verticalOffsetFraction * 2));
    final fitViewport = _viewport.isEmpty
        ? const Size(360, 400)
        : Size(_viewport.width, usableHeight);

    var zoom = maxZoom.clamp(widget.minZoom, widget.maxZoom);
    for (var z = zoom; z >= widget.minZoom; z -= 0.5) {
      final proj = MapProjection(center: mid, zoom: z, viewport: fitViewport);
      final fits = points.every(
        (p) => proj.isVisible(proj.project(p), margin: -padding),
      );
      if (fits) {
        zoom = z;
        break;
      }
      zoom = widget.minZoom;
    }

    return MapCamera(
      center: _shiftCenter(mid, zoom, verticalOffsetFraction),
      zoom: zoom,
    );
  }

  void _animateTo(MapCamera target) {
    _animFrom = _camera;
    _animTo = target;
    _animController.forward(from: 0);
  }

  @override
  void didUpdateWidget(InteractiveMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_onCommand);
      widget.controller?.addListener(_onCommand);
      widget.controller?._syncCamera(_camera);
    }
    if (widget.initialCamera != oldWidget.initialCamera &&
        _gestureStart == null &&
        !_hasInteracted) {
      _camera = widget.initialCamera;
      widget.controller?._syncCamera(_camera);
    }
  }

  void _onScaleStart(ScaleStartDetails details) {
    _cancelAnimation();
    _hasInteracted = true;
    _gestureStart = _camera;
    _gestureStartFocal = details.localFocalPoint;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    final start = _gestureStart;
    if (start == null) return;

    _applyCamera(
      MapCamera.transformed(
        start: start,
        viewport: _viewport,
        focalStart: _gestureStartFocal,
        focalNow: details.localFocalPoint,
        scale: details.scale,
        minZoom: widget.minZoom,
        maxZoom: widget.maxZoom,
      ),
    );
  }

  void _onScaleEnd(ScaleEndDetails details) => _gestureStart = null;

  void _onDoubleTapDown(TapDownDetails details) {
    _cancelAnimation();
    _hasInteracted = true;
    final zoom = math.min(_camera.zoom + 1, widget.maxZoom);
    if (zoom == _camera.zoom) return;

    _applyCamera(
      MapCamera.transformed(
        start: _camera,
        viewport: _viewport,
        focalStart: details.localPosition,
        focalNow: details.localPosition,
        scale: math.pow(2, zoom - _camera.zoom).toDouble(),
        minZoom: widget.minZoom,
        maxZoom: widget.maxZoom,
      ),
    );
  }

  void _onTapUp(TapUpDetails details) {
    final onTap = widget.onTap;
    if (onTap == null || _viewport.isEmpty) return;
    final proj = MapProjection(
      center: _camera.center,
      zoom: _camera.zoom,
      viewport: _viewport,
    );
    onTap(proj.unproject(details.localPosition));
  }

  void _applyCamera(MapCamera camera) {
    setState(() => _camera = camera);
    widget.controller?._syncCamera(camera);
    widget.onCameraChanged?.call(camera);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = Size(constraints.maxWidth, constraints.maxHeight);
        _viewport = viewport;

        final map = Stack(
          children: [
            Positioned.fill(
              child: OsmTileMap(
                latitude: _camera.center.latitude,
                longitude: _camera.center.longitude,
                zoom: _camera.zoom,
                providerConfig: widget.providerConfig,
              ),
            ),
            Positioned.fill(
              child: widget.overlayBuilder(
                context,
                MapProjection(
                  center: _camera.center,
                  zoom: _camera.zoom,
                  viewport: viewport,
                ),
              ),
            ),
          ],
        );

        if (!widget.interactive) return map;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onScaleStart: _onScaleStart,
          onScaleUpdate: _onScaleUpdate,
          onScaleEnd: _onScaleEnd,
          onTapUp: widget.onTap != null ? _onTapUp : null,
          onDoubleTapDown: _onDoubleTapDown,
          onDoubleTap: () {},
          child: map,
        );
      },
    );
  }
}
