import 'package:flutter/material.dart';

import 'package:vngrocery/core/location/geo.dart';
import 'package:vngrocery/data/models.dart';
import 'package:vngrocery/features/explore_map/widgets/explore_map_pins.dart';
import 'package:vngrocery/widgets/map_projection.dart';
import 'package:vngrocery/theme/app_colors.dart';

/// Places a pin over the map at each shop's real coordinates.
///
/// The selected shop is always painted last so its label pill sits cleanly
/// above neighbouring pins.
class ShopPinLayer extends StatelessWidget {
  final List<Shop> shops;
  final String? selectedShopId;
  final ValueChanged<Shop> onSelect;
  final MapProjection projection;
  final GeoPoint? readerAt;

  const ShopPinLayer({
    super.key,
    required this.shops,
    required this.selectedShopId,
    required this.onSelect,
    required this.projection,
    this.readerAt,
  });

  @override
  Widget build(BuildContext context) {
    final showCompactLabels = projection.zoom >= 13.8;
    final unselected = <Shop>[];
    Shop? selected;
    for (final shop in shops) {
      if (shop.id == selectedShopId) {
        selected = shop;
      } else {
        unselected.add(shop);
      }
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (readerAt != null && readerAt!.isSet)
          _positioned(
            projection,
            readerAt!,
            const _ReaderDot(),
            width: 34,
            height: 34,
          ),
        for (final shop in unselected)
          if (_pointOf(shop) case final point?)
            _positioned(
              projection,
              point,
              FloatingShopPin(
                shop: shop,
                selected: false,
                showCompactLabel: showCompactLabels,
                onTap: () => onSelect(shop),
              ),
              width: 140,
              height: 76,
              anchorAtBottom: true,
            ),
        if (selected != null)
          if (_pointOf(selected) case final point?)
            _positioned(
              projection,
              point,
              FloatingShopPin(
                shop: selected,
                selected: true,
                onTap: () => onSelect(selected!),
              ),
              width: 184,
              height: 92,
              anchorAtBottom: true,
            ),
      ],
    );
  }

  static GeoPoint? _pointOf(Shop shop) {
    final point = GeoPoint(shop.latitude, shop.longitude);
    return point.isSet ? point : null;
  }

  Widget _positioned(
    MapProjection projection,
    GeoPoint point,
    Widget child, {
    required double width,
    required double height,
    bool anchorAtBottom = false,
  }) {
    final offset = projection.project(point);
    if (!projection.isVisible(offset, margin: 72)) {
      return const SizedBox.shrink();
    }

    return Positioned(
      left: offset.dx - width / 2,
      top: anchorAtBottom ? offset.dy - height : offset.dy - height / 2,
      width: width,
      height: height,
      child: Align(
        alignment: anchorAtBottom ? Alignment.bottomCenter : Alignment.center,
        child: child,
      ),
    );
  }
}

/// The reader's own position: a blue dot with a soft accuracy halo.
class _ReaderDot extends StatelessWidget {
  const _ReaderDot();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.locationBlue.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
        ),
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: AppColors.locationBlue,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 6,
                spreadRadius: 1,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
