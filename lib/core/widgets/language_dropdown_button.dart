import 'package:flutter/material.dart';

import 'package:vngrocery/l10n/app_localizations.dart';
import 'package:vngrocery/l10n/locale_controller.dart';
import 'package:vngrocery/theme/app_colors.dart';
import 'package:vngrocery/theme/app_palette.dart';

/// Single dropdown button for selecting the application language.
///
/// Tapping it opens a dropdown menu to choose between Vietnamese and English.
/// Replaces multiple separate buttons with a unified, compact dropdown menu.
class LanguageDropdownButton extends StatelessWidget {
  final bool compact;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? borderColor;

  const LanguageDropdownButton({
    super.key,
    this.compact = false,
    this.backgroundColor,
    this.textColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;

    return ValueListenableBuilder<Locale>(
      valueListenable: LocaleController.instance.locale,
      builder: (context, currentLocale, _) {
        final isVi = currentLocale.languageCode == 'vi';
        final currentLabel =
            isVi ? l10n.languageVietnamese : l10n.languageEnglish;
        final currentFlag = isVi ? '🇻🇳' : '🇬🇧';

        return Theme(
          data: Theme.of(context).copyWith(
            hoverColor: Colors.transparent,
            splashColor: Colors.transparent,
          ),
          child: PopupMenuButton<String>(
            tooltip: l10n.languageSelect,
            initialValue: currentLocale.languageCode,
            elevation: 4,
            offset: const Offset(0, 40),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: palette.border,
                width: 1,
              ),
            ),
            color: palette.elevatedCard,
            onSelected: (code) {
              LocaleController.instance.setLocale(Locale(code));
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'vi',
                child: Row(
                  children: [
                    const Text('🇻🇳', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.languageVietnamese,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight:
                              isVi ? FontWeight.bold : FontWeight.w500,
                          color: isVi
                              ? AppColors.primaryGreen
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                    if (isVi)
                      const Icon(
                        Icons.check_circle,
                        color: AppColors.primaryGreen,
                        size: 18,
                      ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'en',
                child: Row(
                  children: [
                    const Text('🇬🇧', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.languageEnglish,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight:
                              !isVi ? FontWeight.bold : FontWeight.w500,
                          color: !isVi
                              ? AppColors.primaryGreen
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                    if (!isVi)
                      const Icon(
                        Icons.check_circle,
                        color: AppColors.primaryGreen,
                        size: 18,
                      ),
                  ],
                ),
              ),
            ],
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 10 : 14,
                vertical: compact ? 6 : 8,
              ),
              decoration: BoxDecoration(
                color: backgroundColor ?? palette.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: borderColor ?? palette.border,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(currentFlag, style: const TextStyle(fontSize: 15)),
                  const SizedBox(width: 6),
                  Text(
                    currentLabel,
                    style: TextStyle(
                      fontSize: compact ? 12 : 13.5,
                      fontWeight: FontWeight.w600,
                      color: textColor ?? Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_drop_down,
                    size: compact ? 18 : 20,
                    color: textColor ?? palette.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
