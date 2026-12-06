import 'package:flutter/material.dart';

import 'package:vngrocery/l10n/app_localizations.dart';
import 'package:vngrocery/theme/app_palette.dart';

import 'seller_shop_text_field.dart';

class SellerShopFields extends StatelessWidget {
  final TextEditingController name;
  final TextEditingController description;
  final TextEditingController address;
  final TextEditingController? phone;
  final TextEditingController? zalo;
  final TextEditingController? openHours;
  final double? latitude;
  final double? longitude;
  final bool locating;
  final VoidCallback? onPickGps;
  final VoidCallback? onPickMap;

  /// Why the shop is being changed. Null while creating one: there is no
  /// previous state to explain.
  final TextEditingController? changeReason;
  final ValueChanged<String> onChanged;

  /// Whether new product comments wait for the owner. Null while creating a
  /// shop: there are no comments to screen yet.
  final bool? commentModeration;
  final ValueChanged<bool>? onCommentModerationChanged;

  const SellerShopFields({
    super.key,
    required this.name,
    required this.description,
    required this.address,
    required this.onChanged,
    this.phone,
    this.zalo,
    this.openHours,
    this.latitude,
    this.longitude,
    this.locating = false,
    this.onPickGps,
    this.onPickMap,
    this.changeReason,
    this.commentModeration,
    this.onCommentModerationChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final hasCoords =
        latitude != null &&
        longitude != null &&
        (latitude!.abs() > 0.0001 || longitude!.abs() > 0.0001);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SellerShopTextField(
          controller: name,
          label: l10n.sellerShopNameLabel,
          icon: Icons.storefront,
          onChanged: onChanged,
        ),
        const SizedBox(height: 12),
        SellerShopTextField(
          controller: description,
          label: l10n.sellerShopDescriptionLabel,
          icon: Icons.notes,
          maxLines: 4,
          onChanged: onChanged,
        ),
        const SizedBox(height: 12),
        SellerShopTextField(
          controller: address,
          label: l10n.sellerShopAddressLabel,
          icon: Icons.location_on,
          onChanged: onChanged,
        ),
        if (onPickGps != null || onPickMap != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: context.palette.mutedSurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      hasCoords ? Icons.my_location : Icons.location_searching,
                      size: 18,
                      color: context.palette.greenInk,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        hasCoords
                            ? '${latitude!.toStringAsFixed(5)}, ${longitude!.toStringAsFixed(5)}'
                            : (isEn
                                  ? 'Set stall GPS so nearby shoppers can find you'
                                  : 'Cập nhật tọa độ GPS để khách quanh chợ tìm thấy sạp'),
                        style: TextStyle(
                          fontSize: 12,
                          color: context.palette.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    if (onPickGps != null)
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: locating ? null : onPickGps,
                        icon: locating
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.my_location, size: 16),
                        label: Text(isEn ? 'Use GPS' : 'Lấy GPS'),
                      ),
                    if (onPickMap != null)
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: onPickMap,
                        icon: const Icon(Icons.map_outlined, size: 16),
                        label: Text(
                          isEn ? 'Pick on map' : 'Chọn trên bản đồ',
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
        if (phone != null) ...[
          const SizedBox(height: 12),
          SellerShopTextField(
            controller: phone!,
            label: isEn ? 'Phone number' : 'Số điện thoại sạp',
            icon: Icons.call_outlined,
            onChanged: onChanged,
          ),
        ],
        if (zalo != null) ...[
          const SizedBox(height: 12),
          SellerShopTextField(
            controller: zalo!,
            label: isEn ? 'Zalo contact (phone or link)' : 'Zalo liên hệ (SĐT hoặc link)',
            icon: Icons.chat_bubble_outline,
            onChanged: onChanged,
          ),
        ],
        if (openHours != null) ...[
          const SizedBox(height: 12),
          SellerShopTextField(
            controller: openHours!,
            label: isEn ? 'Opening hours (e.g. 05:30 - 18:30)' : 'Giờ mở cửa (VD: 05:30 - 18:30)',
            icon: Icons.schedule_outlined,
            onChanged: onChanged,
          ),
        ],
        if (commentModeration != null) ...[
          const SizedBox(height: 12),
          _CommentModerationSwitch(
            value: commentModeration!,
            onChanged: onCommentModerationChanged ?? (_) {},
          ),
        ],
        if (changeReason != null) ...[
          const SizedBox(height: 12),
          SellerShopTextField(
            controller: changeReason!,
            label: l10n.changeReasonLabel,
            icon: Icons.edit_note,
            onChanged: onChanged,
          ),
          const SizedBox(height: 6),
          Text(
            l10n.changeReasonExplainer,
            style: TextStyle(
              fontSize: 12,
              color: context.palette.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ],
    );
  }
}

/// The comment-screening switch, with the price of turning it on stated where
/// the seller decides rather than buried in a help page.
class _CommentModerationSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _CommentModerationSwitch({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    // MergeSemantics + the whole row as the target: the label is the part a
    // thumb lands on and the part TalkBack should read with the switch, not
    // beside it.
    return MergeSemantics(
      child: Material(
        color: palette.mutedSurface,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () => onChanged(!value),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 6, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.sellerCommentsModerationLabel,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Switch(value: value, onChanged: onChanged),
                  ],
                ),
                Text(
                  l10n.sellerCommentsModerationExplainer,
                  style: TextStyle(
                    fontSize: 12,
                    color: palette.textSecondary,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
