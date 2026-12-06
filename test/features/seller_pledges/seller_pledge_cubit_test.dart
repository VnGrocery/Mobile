import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vngrocery/core/network/api_client.dart';
import 'package:vngrocery/core/services/freshness_model.dart';
import 'package:vngrocery/data/api/remote_data_source.dart';
import 'package:vngrocery/data/mock_data.dart';
import 'package:vngrocery/data/repositories.dart';
import 'package:vngrocery/features/seller_pledges/controllers/seller_pledge_state.dart';
import 'package:vngrocery/features/seller_pledges/controllers/seller_pledge_cubit.dart';
import 'package:vngrocery/features/home/category_presenter.dart';
import 'package:vngrocery/l10n/app_localizations.dart';

FreshnessResult _fakeFreshResult({double notFood = 0.02, int foodCount = 10}) {
  return FreshnessResult(
    elapsed: const Duration(milliseconds: 40),
    regions: [
      for (var i = 0; i < 10; i++)
        RegionScore(
          i == 0 ? 'full' : 'r$i',
          i < foodCount ? 8.6 : null,
          0.12,
          i < foodCount ? notFood : 0.95,
        ),
    ],
  );
}

void main() {
  test('SellerPledgeCubit advances capture flow to evaluate step', () async {
    final cubit = SellerPledgeCubit(productId: 'p1');

    await cubit.capture(Uint8List.fromList(const [1, 2, 3]));

    expect(cubit.state.step, 2);
    expect(cubit.state.analyzing, isFalse);

    cubit.close();
  });

  testWidgets('SellerPledgeCubit commits pledge history item', (tester) async {
    late AppLocalizations l10n;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            l10n = AppLocalizations.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    final productId = AppRepositories.instance.products.all().first.id;
    final before = AppRepositories.instance.pledges.ofProduct(productId).length;
    final cubit = SellerPledgeCubit(productId: productId);

    cubit.setCategory('seafood');
    await cubit.commit('9.1', l10n);

    final after = AppRepositories.instance.pledges.ofProduct(productId);
    expect(after.length, before + 1);
    expect(after.first.description, contains('9.1/10'));
    expect(
      after.first.description,
      contains(CategoryPresenter.label(l10n, 'seafood')),
    );
    expect(cubit.state.committed, isTrue);
    expect(cubit.state.committing, isFalse);

    cubit.close();
  });

  test('a photo upload failure is reported, not silently ignored', () async {
    final cubit = SellerPledgeCubit(
      productId: 'p1',
      onDeviceScorer: (_) async => _fakeFreshResult(),
      repositories: AppRepositories.forTesting(
        MockDb.instance,
        RemoteDataSource(
          ApiClient(
            baseUrl: 'http://localhost:5050',
            tokenReader: () => 'token',
            client: MockClient(
              (_) async => http.Response('{"error":"unavailable"}', 503),
            ),
          ),
        ),
      ),
    );

    await cubit.capture(Uint8List.fromList(const [1, 2, 3]));

    expect(cubit.state.step, 1);
    expect(cubit.state.analyzing, isFalse);
    expect(cubit.state.failure, SellerPledgeCaptureFailure.unavailable);

    await cubit.close();
  });

  test('ONNX non-food rejection stops before uploading to server', () async {
    var uploadCalls = 0;
    final cubit = SellerPledgeCubit(
      productId: 'p1',
      onDeviceScorer: (_) async => _fakeFreshResult(notFood: 0.92, foodCount: 0),
      repositories: AppRepositories.forTesting(
        MockDb.instance,
        RemoteDataSource(
          ApiClient(
            baseUrl: 'http://localhost:5050',
            tokenReader: () => 'token',
            client: MockClient((_) async {
              uploadCalls++;
              return http.Response('{}', 200);
            }),
          ),
        ),
      ),
    );

    await cubit.capture(Uint8List.fromList(const [1, 2, 3]));

    expect(uploadCalls, 0);
    expect(cubit.state.step, 1);
    expect(cubit.state.failure, SellerPledgeCaptureFailure.invalidImage);

    await cubit.close();
  });

  test('ONNX score uploads image to /v1/media/images without server AI', () async {
    String? requestedPath;
    final cubit = SellerPledgeCubit(
      productId: 'p1',
      onDeviceScorer: (_) async => _fakeFreshResult(),
      repositories: AppRepositories.forTesting(
        MockDb.instance,
        RemoteDataSource(
          ApiClient(
            baseUrl: 'http://localhost:5050',
            tokenReader: () => 'token',
            client: MockClient((request) async {
              requestedPath = request.url.path;
              return http.Response(
                '{"imageHash":"abc123","imageCid":"bafybeigdyrzt5sfp7udm7hu76uh7y26nf3efuylqabf3oclgtqy55fbzdi","gatewayUrl":"http://10.0.2.2:8080/ipfs/bafybeigdyrzt5sfp7udm7hu76uh7y26nf3efuylqabf3oclgtqy55fbzdi"}',
                201,
              );
            }),
          ),
        ),
      ),
    );

    await cubit.capture(Uint8List.fromList(const [1, 2, 3]));

    expect(requestedPath, '/v1/media/images');
    expect(cubit.state.step, 2);
    expect(cubit.state.aiScore, 8.6);
    expect(cubit.state.imageHash, 'abc123');
    expect(
      cubit.state.imageCid,
      'bafybeigdyrzt5sfp7udm7hu76uh7y26nf3efuylqabf3oclgtqy55fbzdi',
    );

    await cubit.close();
  });
}
