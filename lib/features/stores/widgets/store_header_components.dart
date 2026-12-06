import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:vngrocery/core/ui/app_feedback.dart';
import 'package:vngrocery/core/widgets/shop_avatar.dart';
import 'package:vngrocery/routes/app_routes.dart';
import 'package:vngrocery/utils/format.dart';
import 'package:vngrocery/data/models.dart';
import 'package:vngrocery/l10n/app_localizations.dart';
import 'package:vngrocery/theme/app_colors.dart';
import 'package:vngrocery/theme/app_palette.dart';

class StoreHeader extends StatelessWidget {
  final Shop shop;

  const StoreHeader({super.key, required this.shop});

  void _copy(BuildContext context, String value, String message) {
    Clipboard.setData(ClipboardData(text: value));
    AppFeedback.showSnackBar(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final hasPhone = shop.phone.trim().isNotEmpty;
    final hasZalo = shop.zalo.trim().isNotEmpty;
    final hasHours = shop.openHours.trim().isNotEmpty;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          height: 112,
          color: AppColors.primaryGreen.withValues(alpha: 0.1),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 72),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: palette.card,
                  shape: BoxShape.circle,
                ),
                child: ShopAvatar(shop: shop, radius: 38),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  shop.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: palette.positiveBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.verified,
                      color: AppColors.trustGreen,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      l10n.exploreRatingLabel(formatRating(shop.rating)),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.trustGreen,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              if (shop.address.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: palette.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          shop.address.trim(),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: palette.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (hasHours)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.schedule_outlined,
                        size: 14,
                        color: palette.greenInk,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        shop.openHours.trim(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: palette.greenInk,
                        ),
                      ),
                    ],
                  ),
                ),
              if (shop.description.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Text(
                    shop.description.trim(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: palette.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _QuickActionChip(
                      icon: Icons.directions_outlined,
                      label: isEn ? 'Directions' : 'Chỉ đường',
                      onTap: () => Navigator.pushNamed(
                        context,
                        Routes.exploreMap,
                        arguments: ExploreMapArgs(initialShopId: shop.id),
                      ),
                    ),
                    if (hasPhone)
                      _QuickActionChip(
                        icon: Icons.call_outlined,
                        label: isEn
                            ? 'Call ${shop.phone.trim()}'
                            : 'Gọi ${shop.phone.trim()}',
                        onTap: () => _copy(
                          context,
                          shop.phone.trim(),
                          isEn
                              ? 'Copied stall phone: ${shop.phone.trim()}'
                              : 'Đã sao chép SĐT sạp: ${shop.phone.trim()}',
                        ),
                      ),
                    if (hasZalo)
                      _QuickActionChip(
                        icon: Icons.chat_bubble_outline,
                        label: 'Zalo',
                        onTap: () => _copy(
                          context,
                          shop.zalo.trim(),
                          isEn
                              ? 'Copied Zalo: ${shop.zalo.trim()}'
                              : 'Đã sao chép Zalo: ${shop.zalo.trim()}',
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: palette.card,
      shape: StadiumBorder(side: BorderSide(color: palette.border)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: palette.greenInk),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: palette.greenInk,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
