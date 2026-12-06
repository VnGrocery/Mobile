import 'package:flutter/material.dart';

import 'package:vngrocery/core/location/geo.dart';
import 'package:vngrocery/core/location/location_service.dart';
import 'package:vngrocery/theme/app_colors.dart';
import 'package:vngrocery/theme/app_palette.dart';
import 'package:vngrocery/widgets/interactive_map.dart';
import 'package:vngrocery/widgets/osm_tile_map.dart';

/// Interactive map modal letting a seller drop their stall's exact GPS pin.
class SellerLocationPickerSheet extends StatefulWidget {
  final GeoPoint initialPoint;

  const SellerLocationPickerSheet({super.key, required this.initialPoint});

  static Future<GeoPoint?> show(
    BuildContext context, {
    double? latitude,
    double? longitude,
  }) {
    final point =
        (latitude != null &&
            longitude != null &&
            (latitude != 0 || longitude != 0))
        ? GeoPoint(latitude, longitude)
        : const GeoPoint(10.7769, 106.7009);
    return showModalBottomSheet<GeoPoint>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SellerLocationPickerSheet(initialPoint: point),
    );
  }

  @override
  State<SellerLocationPickerSheet> createState() =>
      _SellerLocationPickerSheetState();
}

class _SellerLocationPickerSheetState extends State<SellerLocationPickerSheet> {
  final _controller = MapCameraController();
  late GeoPoint _selected = widget.initialPoint;
  bool _locating = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _goToGps() async {
    if (_locating) return;
    setState(() => _locating = true);
    final (loc, _) = await LocationService.instance.current();
    if (!mounted) return;
    setState(() => _locating = false);
    if (loc != null && loc.point.isSet) {
      setState(() => _selected = loc.point);
      _controller.moveTo(loc.point, zoom: 16, animate: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final height = MediaQuery.sizeOf(context).height * 0.82;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: palette.elevatedCard,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEn
                            ? 'Pin your stall location'
                            : 'Chọn vị trí sạp trên bản đồ',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        isEn
                            ? 'Drag the map so the red pin lands on your stall'
                            : 'Kéo bản đồ để ghim đỏ nằm đúng vị trí sạp hàng',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: InteractiveMap(
                      initialCamera: MapCamera(center: _selected, zoom: 15.5),
                      controller: _controller,
                      providerConfig: OsmTileProviderConfig.openStreetMap,
                      onCameraChanged: (camera) {
                        setState(() => _selected = camera.center);
                      },
                      overlayBuilder: (_, __) => const SizedBox.shrink(),
                    ),
                  ),
                  // Fixed centre pin so the seller drags the map beneath it.
                  const IgnorePointer(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 36),
                        child: Icon(
                          Icons.location_on,
                          color: AppColors.priceRed,
                          size: 44,
                          shadows: [
                            Shadow(
                              color: Color(0x44000000),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    bottom: 14,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Material(
                          color: palette.elevatedCard,
                          elevation: 3,
                          borderRadius: BorderRadius.circular(12),
                          child: Column(
                            children: [
                              IconButton(
                                onPressed: () => _controller.zoomIn(),
                                icon: const Icon(Icons.add, size: 20),
                              ),
                              Divider(height: 1, color: palette.border),
                              IconButton(
                                onPressed: () => _controller.zoomOut(),
                                icon: const Icon(Icons.remove, size: 20),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Material(
                          color: palette.elevatedCard,
                          elevation: 3,
                          shape: const CircleBorder(),
                          child: IconButton(
                            onPressed: _locating ? null : _goToGps,
                            icon: _locating
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(
                                    Icons.my_location,
                                    color: AppColors.primaryGreen,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEn ? 'Selected coordinates' : 'Tọa độ đã chọn',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        '${_selected.latitude.toStringAsFixed(5)}, ${_selected.longitude.toStringAsFixed(5)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => Navigator.pop(context, _selected),
                  icon: const Icon(Icons.check, size: 18),
                  label: Text(isEn ? 'Confirm pin' : 'Xác nhận vị trí'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
