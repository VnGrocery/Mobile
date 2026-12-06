import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vngrocery/core/widgets/language_dropdown_button.dart';
import 'package:vngrocery/features/account/controllers/session_cubit.dart';
import 'package:vngrocery/l10n/app_localizations.dart';
import 'package:vngrocery/l10n/locale_controller.dart';
import 'package:vngrocery/screens/tabs/account_tab.dart';
import 'package:vngrocery/theme/app_theme.dart';

Widget _host() {
  return BlocProvider(
    create: (_) => SessionCubit(),
    child: ValueListenableBuilder<Locale>(
      valueListenable: LocaleController.instance.locale,
      builder: (context, locale, _) {
        return MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light,
          home: const AccountTab(),
        );
      },
    ),
  );
}

void main() {
  setUp(() {
    LocaleController.instance.setLocale(const Locale('vi'));
  });

  tearDown(() {
    LocaleController.instance.setLocale(const Locale('vi'));
  });

  testWidgets('AccountTab switches all menu settings text when locale changes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_host());

    // In Vietnamese
    expect(find.text('Cài đặt'), findsOneWidget);
    expect(find.text('Chế độ tối'), findsOneWidget);
    expect(find.text('Ngôn ngữ'), findsOneWidget);
    expect(find.text('Sửa hồ sơ'), findsOneWidget);
    expect(find.text('Đổi mật khẩu'), findsOneWidget);
    expect(find.text('Hỗ trợ & Trợ giúp'), findsOneWidget);
    expect(find.text('Đăng xuất'), findsOneWidget);

    // Switch to English
    await tester.tap(find.byType(LanguageDropdownButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();

    // Should now be English
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Dark mode'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Edit profile'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
    expect(find.text('Cài đặt'), findsNothing);
  });
}
