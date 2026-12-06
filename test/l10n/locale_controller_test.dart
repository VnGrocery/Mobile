import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vngrocery/l10n/locale_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    LocaleController.instance.setLocale(const Locale('vi'));
  });

  tearDown(() {
    LocaleController.instance.setLocale(const Locale('vi'));
  });

  test('LocaleController defaults to Vietnamese', () {
    expect(LocaleController.instance.locale.value, const Locale('vi'));
    expect(LocaleController.instance.isVietnamese, isTrue);
    expect(LocaleController.instance.isEnglish, isFalse);
  });

  test('LocaleController setLocale changes locale notifier', () {
    LocaleController.instance.setLocale(const Locale('en'));
    expect(LocaleController.instance.locale.value, const Locale('en'));
    expect(LocaleController.instance.isEnglish, isTrue);
    expect(LocaleController.instance.isVietnamese, isFalse);

    // Switching back
    LocaleController.instance.setLocale(const Locale('vi'));
    expect(LocaleController.instance.locale.value, const Locale('vi'));
    expect(LocaleController.instance.isVietnamese, isTrue);
  });

  test('LocaleController setLocale ignores same locale', () {
    var notified = false;
    void listener() => notified = true;

    LocaleController.instance.locale.addListener(listener);
    LocaleController.instance.setLocale(const Locale('vi'));

    expect(notified, isFalse);
    LocaleController.instance.locale.removeListener(listener);
  });
}
