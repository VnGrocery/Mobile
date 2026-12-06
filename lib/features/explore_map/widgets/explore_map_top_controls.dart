import 'package:flutter/material.dart';
import 'package:vngrocery/l10n/app_localizations.dart';

import 'package:vngrocery/theme/app_colors.dart';
import 'package:vngrocery/theme/app_palette.dart';

class ExploreSearchShell extends StatelessWidget {
  final bool showBackButton;
  final VoidCallback onBack;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;

  const ExploreSearchShell({
    super.key,
    required this.showBackButton,
    required this.onBack,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final hasQuery = (controller?.text.trim().isNotEmpty ?? false);
    return Row(
      children: [
        if (showBackButton) ...[
          Material(
            color: palette.elevatedCard,
            elevation: 4,
            shape: const CircleBorder(),
            child: IconButton(
              onPressed: onBack,
              tooltip: l10n.a11yBack,
              icon: const Icon(Icons.arrow_back),
            ),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Material(
            color: palette.elevatedCard,
            elevation: 4,
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              child: Row(
                children: [
                  const Icon(Icons.search, color: AppColors.gray),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      onChanged: onChanged,
                      onSubmitted: onSubmitted,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: l10n.exploreSearchNearby,
                        hintStyle: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  if (hasQuery)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: onClear,
                      tooltip: l10n.searchClearTooltip,
                      icon: const Icon(Icons.close, size: 18),
                    )
                  else
                    const Icon(
                      Icons.place_outlined,
                      color: AppColors.primaryGreen,
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Compact distance filter chips floating beneath the search bar.
class MapDistanceFilterRow extends StatelessWidget {
  final double? selectedMaxKm;
  final int totalCount;
  final bool hasLocation;
  final ValueChanged<double?> onSelect;

  const MapDistanceFilterRow({
    super.key,
    required this.selectedMaxKm,
    required this.totalCount,
    required this.hasLocation,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final options = <(double?, String)>[
      (null, isEn ? 'All ($totalCount)' : 'Tất cả ($totalCount)'),
      if (hasLocation) (5.0, '≤ 5 km'),
      if (hasLocation) (15.0, '≤ 15 km'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (km, label) in options) ...[
            _FilterPill(
              label: label,
              selected: selectedMaxKm == km,
              onTap: () => onSelect(km),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: selected ? AppColors.primaryGreen : palette.elevatedCard,
      elevation: 3,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: selected
                  ? Colors.white
                  : Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

/// Right-hand map control stack: zoom +/-, fit all pins, map style toggle, and
/// live GPS locate button.
class MapActionRail extends StatelessWidget {
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onFitAll;
  final VoidCallback onToggleStyle;
  final VoidCallback onLocate;
  final bool locating;
  final bool useOsmStandard;

  const MapActionRail({
    super.key,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onFitAll,
    required this.onToggleStyle,
    required this.onLocate,
    this.locating = false,
    this.useOsmStandard = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final isEn = Localizations.localeOf(context).languageCode == 'en';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: palette.elevatedCard,
          elevation: 4,
          borderRadius: BorderRadius.circular(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: isEn ? 'Zoom in' : 'Phóng to',
                onPressed: onZoomIn,
                icon: const Icon(Icons.add, size: 22),
              ),
              Divider(height: 1, thickness: 1, color: palette.border),
              IconButton(
                tooltip: isEn ? 'Zoom out' : 'Thu nhỏ',
                onPressed: onZoomOut,
                icon: const Icon(Icons.remove, size: 22),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Material(
          color: palette.elevatedCard,
          elevation: 4,
          shape: const CircleBorder(),
          child: IconButton(
            tooltip: isEn ? 'Fit all stalls' : 'Xem toàn bộ sạp',
            onPressed: onFitAll,
            icon: const Icon(Icons.zoom_out_map, size: 20),
          ),
        ),
        const SizedBox(height: 10),
        Material(
          color: useOsmStandard
              ? AppColors.primaryGreen
              : palette.elevatedCard,
          elevation: 4,
          shape: const CircleBorder(),
          child: IconButton(
            tooltip: isEn
                ? (useOsmStandard
                      ? 'Switch to street map'
                      : 'Switch to satellite view')
                : (useOsmStandard
                      ? 'Chuyển bản đồ đường phố'
                      : 'Chuyển bản đồ vệ tinh'),
            onPressed: onToggleStyle,
            icon: Icon(
              Icons.layers_outlined,
              size: 20,
              color: useOsmStandard
                  ? Colors.white
                  : Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Material(
          color: palette.elevatedCard,
          elevation: 4,
          shape: const CircleBorder(),
          child: IconButton(
            tooltip: l10n.exploreYourLocation,
            onPressed: locating ? null : onLocate,
            icon: locating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location, color: AppColors.primaryGreen),
          ),
        ),
      ],
    );
  }
}

class LocateUserButton extends StatelessWidget {
  final VoidCallback onPressed;

  const LocateUserButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: context.palette.elevatedCard,
      elevation: 4,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: l10n.exploreYourLocation,
        onPressed: onPressed,
        icon: const Icon(Icons.my_location, color: AppColors.primaryGreen),
      ),
    );
  }
}
