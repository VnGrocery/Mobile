import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vngrocery/core/widgets/language_dropdown_button.dart';
import 'package:vngrocery/features/account/controllers/session_cubit.dart';
import 'package:vngrocery/features/account/widgets/account_menu_components.dart';
import 'package:vngrocery/l10n/app_localizations.dart';
import 'package:vngrocery/l10n/locale_controller.dart';
import 'package:vngrocery/screens/main_screen.dart';
import 'package:vngrocery/features/cart/controllers/cart_bloc.dart';
import 'package:vngrocery/features/cart/controllers/cart_event.dart';
import 'package:vngrocery/theme/app_theme.dart';

Widget _hostMain() {
  return MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => SessionCubit()),
      BlocProvider(create: (_) => CartBloc()..add(const CartStarted())),
    ],
    child: ValueListenableBuilder<Locale>(
      valueListenable: LocaleController.instance.locale,
      builder: (context, locale, _) {
        return MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light,
          home: const MainScreen(),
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

  testWidgets('MainScreen switches to AccountTab and changes language successfully', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_hostMain());
    await tester.pumpAndSettle();

    // Switch to Account tab
    await tester.tap(find.byKey(const ValueKey('nav.tab.account')));
    await tester.pumpAndSettle();

    // Check Vietnamese text
    expect(find.text('Cài đặt'), findsOneWidget);
    expect(find.text('Chế độ tối'), findsOneWidget);
    expect(find.text('Sửa hồ sơ'), findsOneWidget);

    // Tap dropdown in AccountTab
    await tester.tap(find.descendant(
      of: find.byType(AccountLanguageItem),
      matching: find.byType(LanguageDropdownButton),
    ));
    await tester.pumpAndSettle();

    // Tap English
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();

    // Check English text
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Dark mode'), findsOneWidget);
    expect(find.text('Edit profile'), findsOneWidget);
    expect(find.text('Cài đặt'), findsNothing);
  });
}
