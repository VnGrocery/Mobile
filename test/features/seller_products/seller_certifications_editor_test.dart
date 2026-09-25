import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vngrocery/data/models.dart';
import 'package:vngrocery/features/seller_products/widgets/seller_certifications_editor.dart';
import 'package:vngrocery/l10n/app_localizations.dart';

/// The editor reports through a callback, so each test keeps the last list it
/// handed out and asserts on that.
class _Harness {
  List<Certification> published = const [];

  Future<void> pump(
    WidgetTester tester, {
    List<Certification> initial = const [],
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: SellerCertificationsEditor(
              initial: initial,
              onChanged: (value) => published = value,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('a new claim leaves as an OCOP label the server will accept', (
    tester,
  ) async {
    final harness = _Harness();
    await harness.pump(tester);

    await tester.tap(find.byKey(const ValueKey('seller_certs.add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'UBND Tiền Giang');
    await tester.pumpAndSettle();

    expect(harness.published, hasLength(1));
    final claim = harness.published.single;
    expect(claim.kind, 'ocop');
    // The server refuses an OCOP claim with no stars, so the form never
    // publishes one without them.
    expect(claim.ocopStars, inInclusiveRange(1, 5));
    expect(claim.issuer, 'UBND Tiền Giang');
    // A new claim has no id and no verdict of its own.
    expect(claim.certId, isEmpty);
    expect(claim.status, Certification.statusPending);
  });

  testWidgets('an existing claim keeps its id and its verdict', (tester) async {
    final harness = _Harness();
    await harness.pump(
      tester,
      initial: [
        const Certification(
          certId: 'c1',
          kind: 'vietgap',
          issuer: 'Chi cục BVTV',
          status: Certification.statusVerified,
        ),
      ],
    );

    await tester.enterText(
      find.byType(TextField).first,
      'Chi cục BVTV Long An',
    );
    await tester.pumpAndSettle();

    final claim = harness.published.single;
    expect(claim.certId, 'c1');
    // Carried back untouched: only the server may move a verdict, and the
    // server decides for itself that this edit sends it back to the queue.
    expect(claim.status, Certification.statusVerified);
    expect(claim.issuer, 'Chi cục BVTV Long An');
    // Stars belong to OCOP only, or the save is rejected.
    expect(claim.ocopStars, 0);
  });

  testWidgets('removing a claim drops it from what is published', (
    tester,
  ) async {
    final harness = _Harness();
    await harness.pump(
      tester,
      initial: [
        const Certification(certId: 'c1', kind: 'organic'),
        const Certification(certId: 'c2', kind: 'haccp'),
      ],
    );

    await tester.tap(find.byIcon(Icons.close).first);
    await tester.pumpAndSettle();

    expect(harness.published.map((item) => item.certId), ['c2']);
  });
}
