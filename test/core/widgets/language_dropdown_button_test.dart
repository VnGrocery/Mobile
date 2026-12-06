import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vngrocery/core/widgets/language_dropdown_button.dart';
import 'package:vngrocery/features/account/widgets/account_menu_components.dart';
import 'package:vngrocery/l10n/app_localizations.dart';
import 'package:vngrocery/l10n/locale_controller.dart';
import 'package:vngrocery/theme/app_theme.dart';

Widget _host(Widget child) {
  return ValueListenableBuilder<Locale>(
    valueListenable: LocaleController.instance.locale,
    builder: (context, locale, _) {
      return MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        home: Scaffold(body: Center(child: child)),
      );
    },
  );
}

void main() {
  setUp(() {
    LocaleController.instance.setLocale(const Locale('vi'));
  });

  tearDown(() {
    LocaleController.instance.setLocale(const Locale('vi'));
  });

  testWidgets('LanguageDropdownButton renders single dropdown and switches language', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const LanguageDropdownButton()));
    await tester.pumpAndSettle();

    // Initial state: Tiếng Việt
    expect(find.text('Tiếng Việt'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_drop_down), findsOneWidget);

    // Tap the dropdown button to open menu
    await tester.tap(find.byType(LanguageDropdownButton));
    await tester.pumpAndSettle();

    // Dropdown menu items appear
    expect(find.text('English'), findsOneWidget);

    // Select English
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();

    // Now the app is in English
    expect(LocaleController.instance.isEnglish, isTrue);
    expect(find.text('English'), findsOneWidget);

    // Tap again to switch back to Vietnamese
    await tester.tap(find.byType(LanguageDropdownButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tiếng Việt').last);
    await tester.pumpAndSettle();

    expect(LocaleController.instance.isVietnamese, isTrue);
    expect(find.text('Tiếng Việt'), findsOneWidget);
  });

  testWidgets('AccountLanguageItem renders setting label and dropdown button', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const AccountLanguageItem()));
    await tester.pumpAndSettle();

    // Vietnamese label
    expect(find.text('Ngôn ngữ'), findsOneWidget);
    expect(find.text('Tiếng Việt'), findsOneWidget);

    // Switch to English
    await tester.tap(find.byType(LanguageDropdownButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();

    // English label
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
  });
}
