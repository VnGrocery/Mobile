import 'package:vngrocery/core/location/geo.dart';
import 'package:vngrocery/core/location/nearby.dart';
import 'dart:typed_data';

import 'package:vngrocery/core/network/api_client.dart';
import 'package:vngrocery/data/models.dart';

class RemoteDataSource {
  const RemoteDataSource(this.client);
  final ApiClient client;

  /// Shops, optionally narrowed to a circle around [near].
  ///
  /// With [near] set the server returns only what is inside [radiusKm],
  /// nearest first, instead of the whole catalogue for the app to sift
  /// through.
  Future<List<Shop>> shops({
    String query = '',
    GeoPoint? near,
    double radiusKm = NearbyRadius.far,
  }) async {
    final located = near != null && near.isSet;
    final json = await client.get(
      '/v1/shops',
      query: {
        'q': query,
        'pageSize': 100,
        // The three go together; sending one alone is rejected.
        if (located) 'lat': near.latitude,
        if (located) 'lng': near.longitude,
        if (located) 'radiusKm': radiusKm,
      },
    );
    return _maps(json['items']).map(Shop.fromJson).toList();
  }

  /// A product's recorded change history and its price series.
  ///
  /// The server decodes the audit log for us: the stored payload is its own Go
  /// domain struct marshalled directly, which is not a shape this app should
  /// have to know.
  Future<ProductHistory> productHistory(String shopId, String productId) async {
    final json = await client.get(
      '/v1/shops/$shopId/products/$productId/history',
    );
    return ProductHistory.fromJson(json);
  }

  /// The comment section of a product: what was published, plus the counts of
  /// what a moderating shop is holding back.
  Future<ProductCommentThread> productComments(
    String shopId,
    String productId,
  ) async {
    final json = await client.get(
      '/v1/shops/$shopId/products/$productId/comments',
    );
    return ProductCommentThread.fromJson(json);
  }

  /// The owner's moderation queue: everything written across their shop,
  /// optionally narrowed to one status.
  Future<ProductCommentThread> shopComments(
    String shopId, {
    String status = '',
  }) async {
    final json = await client.get(
      '/v1/seller/shops/$shopId/comments',
      query: {if (status.isNotEmpty) 'status': status},
    );
    return ProductCommentThread.fromJson(json);
  }

  /// Writes or rewrites the reader's own comment on a product.
  ///
  /// The server rejects this unless the account has checked this product, and
  /// holds it for the shop when the shop moderates.
  Future<ProductComment> createProductComment(
    String shopId,
    String productId,
    String body,
  ) async {
    final json = await client.post(
      '/v1/shops/$shopId/products/$productId/comments',
      body: {'body': body},
    );
    return ProductComment.fromJson(json);
  }

  /// Publishes or hides one comment. Owner only, and the reason is signed
  /// alongside the decision.
  Future<ProductComment> moderateProductComment(
    String shopId,
    String commentId, {
    required int expectedVersion,
    required bool approve,
    required String reason,
  }) async {
    final json = await client.post(
      '/v1/shops/$shopId/comments/$commentId/moderation',
      body: {
        'expectedVersion': expectedVersion,
        'approve': approve,
        'reason': reason,
      },
    );
    return ProductComment.fromJson(json);
  }

  /// Sets the shop's public reply to one comment. Owner only; a second call
  /// replaces the reply rather than adding to it.
  Future<ProductComment> replyProductComment(
    String shopId,
    String commentId, {
    required int expectedVersion,
    required String body,
  }) async {
    final json = await client.post(
      '/v1/shops/$shopId/comments/$commentId/reply',
      body: {'expectedVersion': expectedVersion, 'body': body},
    );
    return ProductComment.fromJson(json);
  }

  /// Withdraws the reader's own comment.
  Future<ProductComment> deleteProductComment(
    String shopId,
    String commentId, {
    required int expectedVersion,
    required String reason,
  }) async {
    final json = await client.delete(
      '/v1/shops/$shopId/comments/$commentId',
      body: {'expectedVersion': expectedVersion, 'reason': reason},
    );
    return ProductComment.fromJson(json);
  }

  /// Shops and products suggested for the signed-in reader.
  ///
  /// [near] narrows and orders by distance the same way the discovery screens
  /// do; without it the server simply leaves proximity out of the ranking.
  Future<Recommendations> recommendations({
    GeoPoint? near,
    double radiusKm = NearbyRadius.far,
    int limit = 10,
  }) async {
    final located = near != null && near.isSet;
    final json = await client.get(
      '/v1/me/recommendations',
      query: {
        'limit': limit,
        if (located) 'lat': near.latitude,
        if (located) 'lng': near.longitude,
        if (located) 'radiusKm': radiusKm,
      },
    );
    return Recommendations.fromJson(json);
  }

  Future<Shop> shop(String id) async =>
      Shop.fromJson(await client.get('/v1/shops/$id'));

  Future<Shop> myShop() async => Shop.fromJson(await client.get('/v1/me/shop'));

  Future<Shop> saveShop({
    String? id,
    required String name,
    required String description,
    required String address,
    required int version,
    String phone = '',
    String zalo = '',
    String openHours = '',
    double latitude = 0,
    double longitude = 0,

    /// Why the shop is being changed. Required by the server on an update: it
    /// is signed into the event log, so the record says why and not only what.
    String changeReason = '',

    /// Whether new product comments wait for the owner before buyers see them.
    bool commentModeration = false,
  }) async {
    final body = {
      'expectedVersion': version,
      'changeReason': changeReason,
      'name': name,
      'description': description,
      'address': address,
      'phone': phone,
      'zalo': zalo,
      'openHours': openHours,
      'latitude': latitude,
      'longitude': longitude,
      'commentModeration': commentModeration,
    };
    final json = id == null || id.isEmpty
        ? await client.post('/v1/shops', body: body)
        : await client.put('/v1/shops/$id', body: body);
    return Shop.fromJson(json);
  }

  Future<List<Product>> products(String shopId, {bool seller = false}) async {
    final json = await client.get(
      seller
          ? '/v1/seller/shops/$shopId/products'
          : '/v1/shops/$shopId/products',
    );
    return _maps(json['items']).map(Product.fromJson).toList();
  }

  Future<Product> product(String shopId, String productId) async =>
      Product.fromJson(
        await client.get('/v1/shops/$shopId/products/$productId'),
      );

  Future<Product> saveProduct(
    Product product, {
    bool create = true,
    String changeReason = '',
  }) async {
    final body = {
      'productId': product.id,
      'expectedVersion': product.version,
      'changeReason': changeReason,
      'name': product.name,
      'description': product.description,
      'category': product.category,
      'tags': product.tags,
      'imageUrls': product.imageUrls,
      // An update replaces the whole record, so a field left out of this body
      // is a field erased from the signed product. Everything the form can
      // hold has to be sent back, touched or not.
      'specs': product.specs.map((item) => item.toJson()).toList(),
      'descBlocks': product.descBlocks.map((block) => block.toJson()).toList(),
      // Sent back untouched by every edit. The server carries each label's
      // verdict forward by certId, so omitting them here would not just hide
      // them: it would delete a seller's verified OCOP certificate the next
      // time they corrected a price.
      'certifications': product.certifications
          .map((item) => item.toJson())
          .toList(),
      'videos': product.videos.map((item) => item.toJson()).toList(),
      'audios': product.audios.map((item) => item.toJson()).toList(),
      'freshnessNote': product.freshnessNote,
      'freshnessScore': product.freshnessScore,
      'price': product.price,
      if (product.unit.isNotEmpty) 'unit': product.unit,
      'currency': 'VND',
      'status': product.status.toLowerCase(),
    };
    final json = create
        ? await client.post('/v1/shops/${product.shopId}/products', body: body)
        : await client.put(
            '/v1/shops/${product.shopId}/products/${product.id}',
            body: body,
          );
    return Product.fromJson(json);
  }

  /// The reason travels in the query string because the server reads it from
  /// there for deletes; it is signed exactly like the one on an update.
  Future<void> deleteProduct({
    required String shopId,
    required String productId,
    required int expectedVersion,
    required String changeReason,
  }) async {
    await client.delete(
      '/v1/shops/$shopId/products/$productId',
      query: {'expectedVersion': expectedVersion, 'changeReason': changeReason},
    );
  }

  Future<List<Review>> reviews(String shopId) async => (await client.getList(
    '/v1/shops/$shopId/reviews',
  )).map((e) => Review.fromJson(_map(e))).toList();

  /// Writes the reader's review of a shop. The server keeps one per account,
  /// so this both creates and edits.
  ///
  /// [expectedVersion] is the version of the review being replaced, and 0 for
  /// a first review. It used to be hardcoded to 0, so the server refused with
  /// a 409 for anyone who had already reviewed the shop once.
  Future<Review> createReview(
    String shopId,
    int rating,
    String comment, {
    List<String> imageUrls = const [],
    int expectedVersion = 0,
  }) async => Review.fromJson(
    await client.post(
      '/v1/shops/$shopId/reviews',
      body: {
        'expectedVersion': expectedVersion,
        'rating': rating,
        'comment': comment,
        'imageUrls': imageUrls,
      },
    ),
  );

  /// Stores an image and returns what the server made of it: gateway URL, CID
  /// and content hash. Callers that need the hash must take it from here
  /// rather than computing one locally - the record has to point at the bytes
  /// the server actually holds.
  Future<Map<String, Object?>> uploadImageDetails(Uint8List bytes) => client
      .multipart('/v1/media/images', bytes: bytes, filename: 'review.png');

  Future<String?> uploadImage(Uint8List bytes) async {
    final json = await uploadImageDetails(bytes);
    final url = json['gatewayUrl']?.toString() ?? '';
    if (url.isNotEmpty) return url;
    final cid = json['imageCid']?.toString() ?? '';
    if (cid.isNotEmpty) return 'ipfs://$cid';
    final hash = json['imageHash']?.toString() ?? '';
    return hash.isEmpty ? null : 'sha256:$hash';
  }

  /// The reader's messages, newest first, with the unread total.
  ///
  /// The count spans everything, not this page: a badge that stopped at the
  /// page size would stop growing for somebody who never opens the list.
  Future<(List<AppNotification>, int)> notifications({int limit = 50}) async {
    final json = await client.get(
      '/v1/me/notifications',
      query: {'limit': '$limit'},
    );
    final items = (json['items'] as List? ?? const [])
        .whereType<Map<String, Object?>>()
        .map(AppNotification.fromJson)
        .toList();
    return (items, (json['unread'] as num?)?.toInt() ?? 0);
  }

  /// Marks one message read and returns the unread total left.
  Future<int> markNotificationRead(String notificationId) async {
    final json = await client.post(
      '/v1/me/notifications/$notificationId/read',
    );
    return (json['unread'] as num?)?.toInt() ?? 0;
  }

  Future<int> markAllNotificationsRead() async {
    final json = await client.post('/v1/me/notifications/read-all');
    return (json['unread'] as num?)?.toInt() ?? 0;
  }

  /// Stores a demo clip and returns the reference to hang on a product.
  ///
  /// Returns null when the server accepted the bytes but has no gateway to
  /// serve them from, because a product carrying a clip nothing can play is
  /// worse than a product carrying none.
  Future<MediaRef?> uploadClip(
    Uint8List bytes, {
    required String filename,
    int durationSec = 0,
    String title = '',
  }) async {
    final json = await client.multipart(
      '/v1/media/clips',
      bytes: bytes,
      filename: filename,
      field: 'clip',
    );
    final url = json['gatewayUrl']?.toString() ?? '';
    if (url.isEmpty) return null;
    return MediaRef(
      url: url,
      contentType: json['contentType']?.toString() ?? '',
      title: title,
      durationSec: durationSec,
    );
  }

  Future<List<PledgeHistoryItem>> pledges(
    String shopId,
    String productId,
  ) async {
    final json = await client.get(
      '/v1/shops/$shopId/pledges',
      query: {'productId': productId},
    );
    return _maps(json['items']).map(PledgeHistoryItem.fromJson).toList();
  }

  /// The server's blockchain verdict for one pledge.
  ///
  /// Trust information must never block the screen it decorates, so a failed
  /// lookup degrades to a neutral proof instead of throwing.
  Future<PledgeProof> pledgeProof(String shopId, String pledgeId) async {
    try {
      final json = await client.get(
        '/v1/shops/$shopId/pledges/$pledgeId/proof',
      );
      return PledgeProof.fromJson(json);
    } catch (_) {
      return PledgeProof.unknown(pledgeId: pledgeId, shopId: shopId);
    }
  }

  /// Convenience for callers that know a product but not which pledge backs it:
  /// resolves the newest pledge for the product and returns its proof.
  Future<PledgeProof?> latestProductProof(
    String shopId,
    String productId,
  ) async {
    final List<PledgeHistoryItem> items;
    try {
      items = await pledges(shopId, productId);
    } catch (_) {
      return null;
    }
    // The server returns pledges newest-first (ListByShopID sorts by createdAt
    // descending), so the first entry with a pledge id is the current one.
    final withProof = items.where((item) => item.proofId.isNotEmpty).toList();
    if (withProof.isEmpty) return null;
    return pledgeProof(shopId, withProof.first.proofId);
  }

  /// Resolves the lot code on a printed label to the pledge behind it.
  ///
  /// Unauthenticated, like the endpoint: the point of printing a label is that
  /// whoever is holding the crate can read it without an account.
  Future<Map<String, Object?>> bundleByLotCode(String bundleId) =>
      client.get('/v1/bundles/$bundleId');

  Future<Map<String, Object?>> commit({
    required String shopId,
    required String productId,

    /// The seller's own lot code, when they have one. Left empty the server
    /// mints it, which is what the app does: it used to send a counter from
    /// the mock database that restarted at g1 every launch, so two phones
    /// happily claimed the same lot.
    String bundleId = '',
    required double score,
    required String category,
    required double confidence,
    required String imageHash,
    required String imageCid,

    /// Why the seller is recording this score. Hashed and anchored with the
    /// pledge, so it cannot be rewritten later.
    required String note,
  }) => client.post(
    '/v1/seller/commit',
    body: {
      'shopId': shopId,
      'productId': productId,
      'bundleId': bundleId,
      'score': score,
      'category': category,
      'confidence': confidence,
      'imageHash': imageHash,
      'imageCid': imageCid,
      'note': note,
    },
  );

  /// Records what a buyer thought of the produce they were handed.
  ///
  /// Separate from [buyerCheck]: that one proves a bundle is what the seller
  /// pledged, this one is an opinion and the server stores it as
  /// `reviewStatus: self_reported`. Nothing here is verified, and the app must
  /// not present it as if it were.
  Future<Map<String, Object?>> createFreshnessReport({
    required String shopId,
    required String productId,
    required double score,
    required String category,
    required String imageHash,
    String imageCid = '',
    String comment = '',

    /// `manual` when the reporter chose the number, `device` when the model on
    /// their phone did. The server keeps the two apart because only one of
    /// them is worth comparing against its own pass, and it must not be
    /// guessed from the payload.
    String scoreSource = 'manual',

    /// The on-device model's own confidence. Left at 0 for a manual score: a
    /// person dragging a slider has no confidence figure, and inventing one
    /// would make an opinion look measured.
    double confidence = 0,
  }) => client.post(
    '/v1/shops/$shopId/products/$productId/freshness-reports',
    body: {
      'score': score,
      'category': category,
      'comment': comment,
      'imageHash': imageHash,
      'imageCid': imageCid,
      'scoreSource': scoreSource,
      'confidence': confidence,
    },
  );

  Future<Map<String, Object?>> buyerCheck({
    required Uint8List bytes,
    required String pledgeId,
    required String bundleId,
    required String bundleToken,
    // The server takes one of four values and rejects anything else with a
    // 400. `reference_only` is the honest one while the app does not read GPS.
    String locationStatus = 'reference_only',
    double? actualScore,
    String? actualCategory,
    double? actualConfidence,
    String scoreSource = 'onnx_mobile',
  }) => client.multipart(
    '/v1/buyer/check',
    bytes: bytes,
    filename: 'buyer-check.png',
    fields: {
      'pledgeId': pledgeId,
      'bundleId': bundleId,
      'bundleToken': bundleToken,
      'locationStatus': locationStatus,
      if (actualScore != null) 'actualScore': actualScore.toStringAsFixed(2),
      if (actualCategory != null && actualCategory.isNotEmpty)
        'actualCategory': actualCategory,
      if (actualConfidence != null)
        'actualConfidence': actualConfidence.toStringAsFixed(4),
      if (actualScore != null && scoreSource.isNotEmpty)
        'scoreSource': scoreSource,
    },
  );

  Future<VoucherCheckResult> checkVoucher(
    String code,
    String shopId,
    int orderValue,
  ) async {
    final json = await client.post(
      '/v1/vouchers/check',
      body: {'code': code, 'shopId': shopId, 'orderValue': orderValue},
    );
    return VoucherCheckResult(
      voucher: json['voucher'] is Map
          ? Voucher.fromJson(_map(json['voucher']))
          : null,
      valid: json['valid'] == true,
      message: json['message']?.toString() ?? '',
      discountAmount: (json['discountAmount'] as num?)?.toInt() ?? 0,
      finalPrice: (json['finalPrice'] as num?)?.toInt() ?? orderValue,
    );
  }

  /// Live offers across every shop, for the home screen's offer slot.
  Future<List<FeaturedVoucher>> featuredVouchers({int limit = 5}) async {
    final json = await client.get('/v1/vouchers', query: {'limit': limit});
    return _maps(json['items']).map(FeaturedVoucher.fromJson).toList();
  }

  /// The reader's own checks. Nothing else fills this list.
  Future<List<MyCheck>> myChecks() async {
    final json = await client.get('/v1/me/checks');
    return _maps(json['items']).map(MyCheck.fromJson).toList();
  }

  Future<List<({UserVoucher userVoucher, Voucher voucher})>> wallet() async {
    final json = await client.get('/v1/me/vouchers');
    return _maps(json['items'])
        .map(
          (item) => (
            userVoucher: UserVoucher.fromJson(item),
            voucher: Voucher.fromJson(_map(item['voucher'])),
          ),
        )
        .toList();
  }

  /// This reader's own signed trail, newest first.
  ///
  /// No actor is sent: the server answers for whoever holds the session, so a
  /// tampered request cannot ask for somebody else's history.
  Future<List<ActivityEvent>> myActivity({int page = 1, int pageSize = 20}) =>
      client
          .get('/v1/events?page=$page&pageSize=$pageSize')
          .then(
            (json) => _maps(json['items']).map(ActivityEvent.fromJson).toList(),
          );

  /// Re-checks one entry against its hash, its signature and its neighbours.
  Future<ActivityVerification> verifyActivityEvent(String eventId) async =>
      ActivityVerification.fromJson(
        await client.get('/v1/events/$eventId/verify'),
      );

  /// Follows and hearts on one shop or product, with where the totals were
  /// last written on chain.
  Future<Engagement> engagement(String targetType, String targetId) async =>
      Engagement.fromJson(
        await client.get(
          '/v1/engagements?targetType=$targetType&targetId=$targetId',
        ),
      );

  /// Adds this reader's mark or takes it back -- the server decides which from
  /// what it already holds, so a double tap cannot count twice.
  Future<Engagement> toggleEngagement({
    required String targetType,
    required String targetId,
    required String kind,
  }) async => Engagement.fromJson(
    await client.post(
      '/v1/engagements',
      body: {'targetType': targetType, 'targetId': targetId, 'kind': kind},
    ),
  );

  /// Offers a shop is running, with how many claims are left on each.
  Future<List<Voucher>> shopVouchers(String shopId) async {
    // The endpoint answers {items: [...]}, not a bare array, so getList would
    // reject it outright.
    final json = await client.get('/v1/shops/$shopId/vouchers');
    return _maps(json['items']).map(Voucher.fromJson).toList();
  }

  /// Takes one of the offer's claims. The server answers 409 when the offer
  /// has run out or expired; claiming one already held is a plain success.
  Future<({UserVoucher userVoucher, Voucher voucher})> saveVoucher(
    String voucherId,
  ) async => _walletItem(
    await client.post('/v1/me/vouchers', body: {'voucherId': voucherId}),
  );

  /// Creates one of the shop's own offers.
  Future<Voucher> createVoucher({
    required String shopId,
    required String code,
    required String title,
    required int discountValue,
    required bool isPercent,
    required int minSpend,
    required DateTime expiresAt,
    required int totalQuantity,
    String note = '',
  }) async => Voucher.fromJson(
    await client.post(
      '/v1/shops/$shopId/vouchers',
      body: {
        'code': code,
        'title': title,
        'discountValue': discountValue,
        'isPercent': isPercent,
        'minSpend': minSpend,
        'expiresAt': expiresAt.toUtc().toIso8601String(),
        'totalQuantity': totalQuantity,
        'note': note,
        'codeFormat': 'QR',
      },
    ),
  );

  Future<({UserVoucher userVoucher, Voucher voucher})> manualVoucher({
    required String shopId,
    required String code,
    required String title,
    required String note,
    required String codeFormat,
    required DateTime expiresAt,
  }) async => _walletItem(
    await client.post(
      '/v1/me/vouchers/manual',
      body: {
        'shopId': shopId,
        'code': code,
        'title': title,
        'note': note,
        'codeFormat': codeFormat,
        'expiresAt': expiresAt.toUtc().toIso8601String(),
      },
    ),
  );

  Future<({UserVoucher userVoucher, Voucher voucher})> useVoucher(
    String id,
  ) async => _walletItem(await client.post('/v1/me/vouchers/$id/use'));

  ({UserVoucher userVoucher, Voucher voucher}) _walletItem(
    Map<String, Object?> json,
  ) => (
    userVoucher: UserVoucher.fromJson(json),
    voucher: Voucher.fromJson(_map(json['voucher'])),
  );
}

Map<String, Object?> _map(Object? value) =>
    (value as Map).cast<String, Object?>();
List<Map<String, Object?>> _maps(Object? value) =>
    (value as List? ?? const []).map(_map).toList();
