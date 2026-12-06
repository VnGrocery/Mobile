import 'package:flutter/material.dart';
import 'package:vngrocery/core/location/geo.dart';
import 'package:vngrocery/core/location/nearby.dart';
import 'package:vngrocery/core/location/route_service.dart';
import 'package:vngrocery/core/widgets/trust_score_card.dart';
import 'package:vngrocery/l10n/app_localizations.dart';

import 'package:vngrocery/core/ui/app_sheet.dart';
import 'package:vngrocery/data/models.dart';
import 'package:vngrocery/routes/app_routes.dart';
import 'package:vngrocery/theme/app_colors.dart';
import 'package:vngrocery/theme/app_palette.dart';
import 'package:vngrocery/utils/format.dart';

class ExploreMapBottomSheet extends StatelessWidget {
  final ScrollController controller;
  final List<Nearby<Shop>> entries;
  final String? selectedShopId;
  final ValueChanged<Shop> onSelectShop;
  final Shop? selectedShop;
  final MapRoute? activeRoute;
  final bool routing;
  final VoidCallback? onRouteTap;
  final VoidCallback? onOpenExternalMaps;
  final double bottomContentInset;
  final bool locating;
  final bool outsideRange;

  const ExploreMapBottomSheet({
    super.key,
    required this.controller,
    required this.entries,
    required this.selectedShopId,
    required this.onSelectShop,
    required this.selectedShop,
    required this.bottomContentInset,
    this.activeRoute,
    this.routing = false,
    this.onRouteTap,
    this.onOpenExternalMaps,
    this.locating = false,
    this.outsideRange = false,
  });

  static String formatKm(double km) {
    if (km < 1) return '${(km * 1000).round()} m';
    return '${km.toStringAsFixed(km >= 10 ? 0 : 1)} km';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final selected = selectedShop;
    final selectedHasCoords =
        selected != null &&
        GeoPoint(selected.latitude, selected.longitude).isSet;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.elevatedCard,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: ListView(
        controller: controller,
        padding: EdgeInsets.fromLTRB(16, 10, 16, 24 + bottomContentInset),
        children: [
          const Center(child: AppSheetHandle()),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.exploreNearbyTitle,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (!locating && entries.isNotEmpty)
                      Text(
                        isEn
                            ? '${entries.length} stalls on map'
                            : '${entries.length} sạp hàng trên bản đồ',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              if (selected != null)
                FilledButton(
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                  onPressed: () => Navigator.pushNamed(
                    context,
                    Routes.storeDetail,
                    arguments: StoreDetailArgs(selected.id),
                  ),
                  child: Text(l10n.exploreViewStore),
                ),
            ],
          ),
          if (selected != null && selectedHasCoords) ...[
            const SizedBox(height: 10),
            _SelectedRouteBar(
              shop: selected,
              route: activeRoute,
              routing: routing,
              onRouteTap: onRouteTap,
              onOpenExternalMaps: onOpenExternalMaps,
            ),
          ],
          const SizedBox(height: 12),
          if (locating && entries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  l10n.mapLocatingTitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            )
          else if (entries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  Text(
                    l10n.exploreNoResults,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isEn
                        ? 'Try clearing search or widening the distance filter.'
                        : 'Thử xoá từ khoá hoặc chọn bộ lọc khoảng cách rộng hơn.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          else ...[
            if (outsideRange)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  l10n.homeOutsideRangeNotice,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            for (final entry in entries)
              ExploreMapShopTile(
                shop: entry.item,
                distanceKm: entry.distanceKm,
                selected: entry.item.id == selectedShopId,
                onTap: () => onSelectShop(entry.item),
              ),
          ],
        ],
      ),
    );
  }
}

class _SelectedRouteBar extends StatelessWidget {
  final Shop shop;
  final MapRoute? route;
  final bool routing;
  final VoidCallback? onRouteTap;
  final VoidCallback? onOpenExternalMaps;

  const _SelectedRouteBar({
    required this.shop,
    required this.route,
    required this.routing,
    required this.onRouteTap,
    required this.onOpenExternalMaps,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  shop.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              if (shop.trustSummary case final trust? when trust.hasData) ...[
                const SizedBox(width: 8),
                TrustGradeChip(summary: trust),
              ],
            ],
          ),
          if (shop.address.trim().isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              shop.address.trim(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              if (routing)
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else if (route != null)
                Expanded(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.directions_bike_outlined,
                        size: 16,
                        color: AppColors.locationBlue,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          '${route!.formatDistance()} · ${route!.formatDuration(isEn: isEn)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.locationBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Expanded(
                  child: Text(
                    shop.openHours.trim().isNotEmpty
                        ? shop.openHours.trim()
                        : (isEn ? 'Ready for directions' : 'Sẵn sàng chỉ đường'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              if (onRouteTap != null)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                  ),
                  onPressed: onRouteTap,
                  icon: const Icon(Icons.alt_route, size: 15),
                  label: Text(
                    isEn ? 'Route' : 'Xem đường',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              if (onOpenExternalMaps != null) ...[
                const SizedBox(width: 6),
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                  ),
                  onPressed: onOpenExternalMaps,
                  icon: const Icon(Icons.navigation_outlined, size: 15),
                  label: Text(
                    isEn ? 'Maps' : 'Chỉ đường',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class ExploreMapShopTile extends StatelessWidget {
  final Shop shop;
  final double? distanceKm;
  final bool selected;
  final VoidCallback onTap;

  const ExploreMapShopTile({
    super.key,
    required this.shop,
    this.distanceKm,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final hasCoords = GeoPoint(shop.latitude, shop.longitude).isSet;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selected ? palette.positiveBg : palette.card,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: palette.elevatedCard,
                  child: Icon(
                    selected ? Icons.place : Icons.storefront,
                    color: selected
                        ? AppColors.priceRed
                        : AppColors.primaryGreen,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shop.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        shop.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star,
                          size: 14,
                          color: AppColors.warningOrange,
                        ),
                        Text(
                          ' ${formatRating(shop.rating)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      distanceKm != null
                          ? ExploreMapBottomSheet.formatKm(distanceKm!)
                          : (hasCoords
                                ? ''
                                : (isEn ? 'No pin' : 'Chưa định vị')),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: distanceKm != null
                            ? AppColors.primaryGreen
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
