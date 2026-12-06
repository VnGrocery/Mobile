import 'package:flutter/material.dart';

import 'package:vngrocery/data/models.dart';
import 'package:vngrocery/theme/app_colors.dart';
import 'package:vngrocery/theme/app_palette.dart';

class FloatingShopPin extends StatelessWidget {
  final Shop shop;
  final bool selected;
  final bool showCompactLabel;
  final VoidCallback onTap;

  const FloatingShopPin({
    super.key,
    required this.shop,
    required this.selected,
    this.showCompactLabel = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final showLabel = selected || showCompactLabel;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 160),
        scale: selected ? 1.08 : 1,
        alignment: Alignment.bottomCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showLabel)
              Container(
                constraints: BoxConstraints(maxWidth: selected ? 164 : 118),
                padding: EdgeInsets.symmetric(
                  horizontal: selected ? 10 : 7,
                  vertical: selected ? 5 : 3,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.primaryGreen
                      : palette.elevatedCard.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(14),
                  border: selected
                      ? Border.all(color: Colors.white, width: 1.5)
                      : Border.all(color: palette.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: selected ? 0.18 : 0.1),
                      blurRadius: selected ? 10 : 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  shop.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: selected ? 11.5 : 10,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? Colors.white
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            const SizedBox(height: 1),
            Icon(
              Icons.location_on,
              color: selected ? AppColors.priceRed : AppColors.primaryGreen,
              size: selected ? 42 : 34,
              shadows: const [
                Shadow(
                  color: Color(0x40000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
