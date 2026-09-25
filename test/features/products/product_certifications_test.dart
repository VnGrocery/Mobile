import 'package:flutter_test/flutter_test.dart';
import 'package:vngrocery/data/models.dart';
import 'package:vngrocery/features/products/widgets/product_certifications.dart';
import 'package:vngrocery/features/products/widgets/product_media_clips.dart';

Certification cert(String kind, String status, {bool expired = false}) =>
    Certification(
      certId: '$kind-$status',
      kind: kind,
      status: status,
      expired: expired,
    );

void main() {
  test('a rejected label is never shown to a buyer', () {
    final shown = ProductCertifications.visible([
      cert('ocop', Certification.statusRejected),
      cert('vietgap', Certification.statusVerified),
    ]);

    expect(shown.map((item) => item.kind), ['vietgap']);
  });

  test('verified and current labels come before pending and lapsed ones', () {
    final shown = ProductCertifications.visible([
      cert('haccp', Certification.statusPending),
      cert('organic', Certification.statusVerified, expired: true),
      cert('globalgap', Certification.statusVerified),
    ]);

    expect(shown.map((item) => item.kind), ['globalgap', 'haccp', 'organic']);
  });

  test('a verified label that has expired is not trusted', () {
    expect(cert('ocop', Certification.statusVerified).trusted, isTrue);
    expect(
      cert('ocop', Certification.statusVerified, expired: true).trusted,
      isFalse,
    );
    expect(cert('ocop', Certification.statusPending).trusted, isFalse);
  });

  test('labels and clips survive a parse and save round trip', () {
    // An edit sends the whole product back, so anything lost here is deleted
    // from the signed record the next time a seller fixes a typo.
    final product = Product.fromJson({
      'productId': 'p1',
      'shopId': 's1',
      'name': 'Cam sành',
      'description': '',
      'category': 'fruit',
      'freshnessScore': 8,
      'freshnessNote': '',
      'price': 30000,
      'certifications': [
        {
          'certId': 'c1',
          'kind': 'ocop',
          'ocopStars': 4,
          'issuer': 'UBND tỉnh',
          'status': 'verified',
          'expiresAt': '2030-01-01T00:00:00Z',
        },
      ],
      'videos': [
        {'cid': 'https://gw.test/v1.mp4', 'durationSec': 75, 'title': 'Vườn'},
      ],
      'audios': [
        {'cid': 'https://gw.test/a1.m4a'},
      ],
    });

    expect(product.certifications.single.ocopStars, 4);
    expect(product.certifications.single.expiresAt, isNotNull);
    expect(product.videos.single.url, 'https://gw.test/v1.mp4');
    expect(product.audios.single.url, 'https://gw.test/a1.m4a');

    final body = product.toJson();
    expect(
      (body['certifications'] as List).single,
      containsPair('certId', 'c1'),
    );
    // Status is the server's ruling, so the app must not send one back.
    expect((body['certifications'] as List).single, isNot(contains('status')));
    expect(
      (body['videos'] as List).single,
      containsPair('cid', 'https://gw.test/v1.mp4'),
    );
  });

  test('a product from a server that predates these fields still parses', () {
    final product = Product.fromJson({
      'productId': 'p1',
      'shopId': 's1',
      'name': 'Rau',
      'description': '',
      'category': 'fruit',
      'freshnessScore': 8,
      'freshnessNote': '',
      'price': 30000,
    });

    expect(product.certifications, isEmpty);
    expect(product.videos, isEmpty);
    expect(product.audios, isEmpty);
  });

  test('clip duration reads as minutes and seconds, or nothing at all', () {
    expect(ProductMediaClips.durationLabel(75), '1:15');
    expect(ProductMediaClips.durationLabel(9), '0:09');
    expect(ProductMediaClips.durationLabel(0), '');
  });
}
