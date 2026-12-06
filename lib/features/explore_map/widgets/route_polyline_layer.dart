import 'package:flutter/material.dart';

import 'package:vngrocery/core/location/route_service.dart';
import 'package:vngrocery/theme/app_colors.dart';
import 'package:vngrocery/widgets/map_projection.dart';

/// Draws a routed polyline between the reader and the selected shop, with a
/// subtle white halo so the path stays readable over any map tile style.
class RoutePolylineLayer extends StatelessWidget {
  final MapRoute route;
  final MapProjection projection;

  const RoutePolylineLayer({
    super.key,
    required this.route,
    required this.projection,
  });

  @override
  Widget build(BuildContext context) {
    final projected = [
      for (final point in route.points) projection.project(point),
    ];
    if (projected.length < 2) return const SizedBox.shrink();

    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final mid = projected[projected.length ~/ 2];
    final showBadge = projection.isVisible(mid, margin: -16);

    return IgnorePointer(
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _RoutePainter(
                points: projected,
                dashed: !route.isRoadRoute,
              ),
            ),
          ),
          if (showBadge)
            Positioned(
              left: (mid.dx - 54).clamp(
                8.0,
                (projection.viewport.width - 116).clamp(8.0, double.infinity),
              ),
              top: (mid.dy - 14).clamp(
                8.0,
                (projection.viewport.height - 36).clamp(8.0, double.infinity),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.locationBlue,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white, width: 1.5),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  '${route.formatDistance()} · ${route.formatDuration(isEn: isEn)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  final List<Offset> points;
  final bool dashed;

  const _RoutePainter({required this.points, required this.dashed});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final haloPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final linePaint = Paint()
      ..color = AppColors.locationBlue
      ..strokeWidth = 4.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (!dashed) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(path, haloPaint);
      canvas.drawPath(path, linePaint);
      return;
    }

    // Dashed straight-line fallback when offline.
    for (var i = 0; i < points.length - 1; i++) {
      final start = points[i];
      final end = points[i + 1];
      final delta = end - start;
      final total = delta.distance;
      if (total <= 0) continue;
      final unit = delta / total;
      const dashLen = 10.0;
      const gapLen = 7.0;
      var cursor = 0.0;
      while (cursor < total) {
        final next = (cursor + dashLen).clamp(0.0, total);
        final a = start + unit * cursor;
        final b = start + unit * next;
        canvas.drawLine(a, b, haloPaint);
        canvas.drawLine(a, b, linePaint);
        cursor += dashLen + gapLen;
      }
    }
  }

  @override
  bool shouldRepaint(_RoutePainter oldDelegate) =>
      oldDelegate.points != points || oldDelegate.dashed != dashed;
}
