import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:vngrocery/core/bloc/close_safe_emit.dart';

import 'package:vngrocery/core/network/api_exception.dart';
import 'package:vngrocery/core/services/freshness_model.dart';
import 'package:vngrocery/core/utils/media_url.dart';
import 'package:vngrocery/data/models.dart';
import 'package:vngrocery/data/repositories.dart';
import 'package:vngrocery/features/home/category_presenter.dart';
import 'package:vngrocery/features/seller_pledges/seller_pledge_presenter.dart';
import 'package:vngrocery/l10n/app_localizations.dart';
import 'seller_pledge_state.dart';

typedef OnDeviceFreshnessScorer = Future<FreshnessResult> Function(Uint8List photo);

class SellerPledgeCubit extends Cubit<SellerPledgeState> with CloseSafeEmit {
  final AppRepositories _repositories;
  final String productId;
  final OnDeviceFreshnessScorer _onDeviceScorer;

  SellerPledgeCubit({
    required this.productId,
    AppRepositories? repositories,
    OnDeviceFreshnessScorer? onDeviceScorer,
  }) : _repositories = repositories ?? AppRepositories.instance,
       _onDeviceScorer = onDeviceScorer ?? _defaultOnDeviceScorer,
       super(SellerPledgeState.initial());

  static Future<FreshnessResult> _defaultOnDeviceScorer(Uint8List photo) async {
    final model = await FreshnessModel.load();
    return model.score(photo);
  }

  void back() {
    if (state.step <= 1) return;
    emit(state.copyWith(step: state.step - 1, committed: false));
  }

  /// [photo] is the seller's own picture. Freshness scoring runs exclusively on
  /// device via the bundled ONNX model (zero server AI), and the photo is
  /// uploaded to IPFS via `/v1/media/images` to obtain its SHA-256 hash and CID.
  Future<void> capture(Uint8List photo) async {
    if (state.analyzing) return;
    emit(
      state.copyWith(
        analyzing: true,
        committed: false,
        failure: SellerPledgeCaptureFailure.none,
      ),
    );
    final remote = _repositories.pledges.remote;
    if (remote == null) {
      emit(state.copyWith(analyzing: false, step: 2));
      return;
    }
    try {
      final freshness = await _onDeviceScorer(photo);
      if (!freshness.isFood || freshness.tooFar) {
        emit(
          state.copyWith(
            analyzing: false,
            failure: SellerPledgeCaptureFailure.invalidImage,
          ),
        );
        return;
      }

      final uploaded = await remote.uploadImageDetails(photo);
      final rawCid = uploaded['imageCid']?.toString() ?? '';
      final imageHash = uploaded['imageHash']?.toString() ?? '';
      final productCategory = _repositories.products.byIdOrNull(productId)?.category.trim() ?? '';
      final nextCategory = CategoryPresenter.selectable.contains(productCategory)
          ? productCategory
          : state.category;

      emit(
        state.copyWith(
          analyzing: false,
          step: 2,
          aiScore: double.parse(freshness.score.toStringAsFixed(1)),
          confidence: freshness.confidence,
          imageHash: imageHash,
          imageCid: extractIpfsCid(rawCid),
          category: nextCategory,
        ),
      );
    } on ApiException catch (error) {
      emit(state.copyWith(analyzing: false, failure: _failureFor(error)));
    } catch (_) {
      emit(
        state.copyWith(
          analyzing: false,
          failure: SellerPledgeCaptureFailure.failed,
        ),
      );
    }
  }

  static SellerPledgeCaptureFailure _failureFor(ApiException error) {
    return switch (error.statusCode) {
      400 || 413 => SellerPledgeCaptureFailure.invalidImage,
      503 => SellerPledgeCaptureFailure.unavailable,
      _ => SellerPledgeCaptureFailure.failed,
    };
  }

  void setCategory(String category) {
    emit(state.copyWith(category: category, committed: false));
  }

  void continueToConfirm() {
    emit(state.copyWith(step: 3, committed: false));
  }

  Future<String?> commit(
    String rawScore,
    AppLocalizations l10n, {
    String note = '',
  }) async {
    if (state.committing) return null;
    emit(state.copyWith(committing: true, committed: false));
    final score = SellerPledgePresenter.normalizedScore(rawScore);
    final remote = _repositories.pledges.remote;
    if (remote != null) {
      try {
        final product = _repositories.products.byId(productId);
        final result = await remote.commit(
          shopId: product.shopId,
          productId: productId,
          // No bundleId: the server mints the lot code. This used to pass
          // ids.nextId(), the mock database's counter, so the code printed on
          // a crate was g1, g2 - restarting at g1 on the next launch.
          score: double.parse(score),
          category: state.category,
          confidence: state.confidence,
          imageHash: state.imageHash,
          imageCid: state.imageCid,
          note: note.trim(),
        );
        _repositories.pledges.latestQrPayload = result;
        await _repositories.pledges.refresh(product.shopId, productId);
        emit(state.copyWith(committing: false, committed: true));
        return result['pledgeId']?.toString();
      } catch (_) {
        // Returning null here was indistinguishable from the offline path, so
        // the screen announced a record that the server had refused.
        emit(state.copyWith(committing: false));
        rethrow;
      }
    }
    _repositories.pledges.add(
      productId,
      PledgeHistoryItem(
        time: l10n.sellerPledgeRecordTimeJustNow,
        title: l10n.sellerPledgeRecordTitle,
        description: SellerPledgePresenter.recordDescription(
          score: score,
          category: state.category,
          l10n: l10n,
        ),
        isVerified: true,
        hasProof: true,
        proofId: _repositories.ids.nextId(),
      ),
    );
    emit(state.copyWith(committing: false, committed: true));
    return null;
  }
}
