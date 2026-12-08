import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import 'package:vngrocery/core/network/api_exception.dart';
import 'package:vngrocery/core/services/camera_devices.dart';
import 'package:vngrocery/core/services/freshness_model.dart';
import 'package:vngrocery/data/models.dart';
import 'package:vngrocery/data/repositories.dart';
import 'package:vngrocery/data/session.dart';
import 'package:vngrocery/features/buyer_check/buyer_check_presenter.dart';
import 'package:vngrocery/features/scanner/widgets/scanner_components.dart';
import 'package:vngrocery/l10n/app_localizations.dart';
import 'package:vngrocery/routes/app_routes.dart';
import 'package:vngrocery/screens/qr_scan_screen.dart';

class ScannerScreen extends StatefulWidget {
  final double bottomContentInset;

  /// Whether this tab is the one on screen.
  ///
  /// The tabs live in an IndexedStack, so this screen is built as soon as the
  /// app starts. Opening the camera there kept it powered for the whole
  /// session, which pinned the camera HAL at 60% CPU and made the app hang.
  final bool active;

  /// Called when the close (X) button is tapped.
  ///
  /// This screen lives as a tab inside the buyer's IndexedStack, so it is not
  /// a pushed route. Calling Navigator.pop here would pop the MainScreen route
  /// itself and strand the app on the cancelled-route/blank screen. When a
  /// callback is supplied (the tab case) it switches back to a real tab
  /// instead; when it is null (opened as the `scan` route) the button falls
  /// back to popping the route it was actually pushed on.
  final VoidCallback? onClose;

  const ScannerScreen({
    super.key,
    this.bottomContentInset = 0,
    this.active = true,
    this.onClose,
  });

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  CameraController? _camera;
  FreshnessResult? _result;
  bool _verifying = false;
  String? _cameraError;
  bool _noCamera = false;

  /// Bundle scanned from a seller label. Without it the photo can only be
  /// classified locally; the server needs the token to check it against a
  /// pledge.
  BundleToken? _bundle;

  @override
  void initState() {
    super.initState();
    if (widget.active) _initCamera();
  }

  @override
  void didUpdateWidget(covariant ScannerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active == oldWidget.active) return;
    if (widget.active) {
      _initCamera();
    } else {
      _closeCamera();
    }
  }

  Future<void> _closeCamera() async {
    final camera = _camera;
    _camera = null;
    if (mounted) setState(() {});
    await camera?.dispose();
  }

  Future<void> _initCamera() async {
    if (_camera != null) return;
    try {
      final cameras = await cachedCameras();
      // Localised where it is shown, not here: reading context after an await
      // is unsafe.
      if (cameras.isEmpty) {
        if (mounted) setState(() => _noCamera = true);
        return;
      }
      final camera = CameraController(
        cameras.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await camera.initialize();
      if (!mounted) {
        await camera.dispose();
        return;
      }
      _camera = camera;
      setState(() {});
    } catch (error) {
      if (mounted) setState(() => _cameraError = error.toString());
    }
  }

  /// Runs [push] with our camera released, and reopens it on the way back.
  ///
  /// Nothing stacked on top of this screen wants our preview, and the QR
  /// scanner opens a camera of its own - two clients on one device, which some
  /// phones refuse outright. Holding it open behind a page the buyer is
  /// reading keeps the HAL awake for nothing, which is the same cost that
  /// made [ScannerScreen.active] necessary.
  Future<void> _pushWithCameraClosed(Future<void> Function() push) async {
    await _closeCamera();
    await push();
    if (mounted && widget.active) await _initCamera();
  }

  Future<void> _scanCode() {
    return _pushWithCameraClosed(() async {
      final token = await Navigator.push<BundleToken>(
        context,
        MaterialPageRoute(builder: (_) => const QrScanScreen()),
      );
      if (token == null || !mounted) return;
      if (token.isLotCode) {
        await _attachLotCode(token);
        return;
      }
      setState(() => _bundle = token);
    });
  }

  /// Resolves a printed crate label (`LO-...`) and attaches it to the scanner
  /// so the shopper can immediately photograph the produce to verify freshness
  /// (and unlock commenting), or tap to open the lot log directly.
  Future<void> _attachLotCode(BundleToken token) async {
    final remote = AppRepositories.instance.pledges.remote;
    final l10n = AppLocalizations.of(context);
    if (remote == null) {
      _showMessage(l10n.lotLookupFailed);
      return;
    }
    Map<String, Object?> pledge;
    setState(() => _verifying = true);
    try {
      pledge = await remote.bundleByLotCode(token.bundleId);
    } catch (error) {
      if (!mounted) return;
      _showMessage(
        error is ApiException && error.statusCode == 404
            ? l10n.lotNotFound
            : l10n.lotLookupFailed,
      );
      return;
    } finally {
      if (mounted) setState(() => _verifying = false);
    }

    final pledgeId = pledge['pledgeId']?.toString() ?? '';
    final productId = pledge['productId']?.toString() ?? '';
    final shopId = pledge['shopId']?.toString() ?? '';
    if (!mounted) return;
    if (productId.isEmpty || shopId.isEmpty) {
      _showMessage(l10n.lotLookupFailed);
      return;
    }
    // Attach resolved lot metadata so the buyer can snap a photo right away
    // using the static lot code (bundleToken sent as empty string).
    setState(() {
      _bundle = BundleToken(
        raw: '',
        pledgeId: pledgeId,
        bundleId: token.bundleId,
        shopId: shopId,
        productId: productId,
        expiresAt: null,
      );
    });
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    _showMessage(
      isEn
          ? 'Lot ${token.bundleId} loaded. Take a photo to check freshness!'
          : 'Đã nhận lô ${token.bundleId}. Chụp ảnh sản phẩm để kiểm tra độ tươi!',
    );
  }

  Future<void> _openLot(String lotCode) async {
    final remote = AppRepositories.instance.pledges.remote;
    final l10n = AppLocalizations.of(context);
    if (remote == null) {
      _showMessage(l10n.lotLookupFailed);
      return;
    }
    // The spinner covers the lookup only. It used to wrap the push as well,
    // which left it turning underneath the product page for as long as the
    // buyer read it.
    Map<String, Object?> pledge;
    setState(() => _verifying = true);
    try {
      pledge = await remote.bundleByLotCode(lotCode);
    } catch (error) {
      if (!mounted) return;
      _showMessage(
        error is ApiException && error.statusCode == 404
            ? l10n.lotNotFound
            : l10n.lotLookupFailed,
      );
      return;
    } finally {
      if (mounted) setState(() => _verifying = false);
    }

    final productId = pledge['productId']?.toString() ?? '';
    final shopId = pledge['shopId']?.toString() ?? '';
    if (!mounted) return;
    if (productId.isEmpty || shopId.isEmpty) {
      _showMessage(l10n.lotLookupFailed);
      return;
    }
    // Awaited so the caller knows when the buyer is back and the camera is
    // worth reopening; without it the preview restarts behind the page they
    // just opened.
    await Navigator.pushNamed(
      context,
      Routes.productDetail,
      arguments: ProductDetailArgs(
        shopId: shopId,
        productId: productId,
        // The rest of the pledge travels with it. Taking only the ids sent the
        // buyer to a page showing the product's newest score, which is a
        // different crate from the one whose label they just scanned.
        lotCode: lotCode,
        lot: PledgeHistoryItem.fromJson(pledge),
      ),
    );
  }

  /// Takes the photo, scores it on-device using ONNX (zero server AI), and
  /// sends the verified mobile score to the server to compare against the
  /// scanned pledge.
  Future<void> _captureAndCheck() async {
    if (_bundle != null && !SessionManager.instance.isLoggedIn) {
      final isEn = Localizations.localeOf(context).languageCode == 'en';
      _showMessage(
        isEn
            ? 'Sign in to submit a stall check against this lot.'
            : 'Vui lòng đăng nhập để gửi kiểm tra đối chiếu lô hàng này.',
      );
      await _pushWithCameraClosed(
        () => Navigator.pushNamed(context, Routes.auth),
      );
      return;
    }
    final bytes = await _capture();
    if (bytes == null) return;
    setState(() => _verifying = true);
    try {
      final result = await _predictLocally(bytes, announceFailure: true);
      if (result == null || !mounted) return;
      final l10n = AppLocalizations.of(context);
      if (!result.isFood) {
        _showMessage(l10n.freshnessModeDeviceNotFood);
        return;
      }
      if (result.tooFar) {
        _showMessage(l10n.freshnessModeDeviceTooFar);
        return;
      }
      if (_bundle != null) {
        await _sendBuyerCheck(bytes, result);
      }
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  /// Classifies a photo on the phone without sending it anywhere.
  Future<void> _captureAndAnalyse() async {
    final bytes = await _capture();
    if (bytes == null) return;
    setState(() => _verifying = true);
    try {
      await _predictLocally(bytes, announceFailure: true);
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  /// Returns the photo bytes, or null when the shutter itself failed.
  Future<Uint8List?> _capture() async {
    final camera = _camera;
    if (_verifying || camera == null || !camera.value.isInitialized) {
      return null;
    }
    try {
      final file = await camera.takePicture();
      return await file.readAsBytes();
    } catch (_) {
      if (mounted) {
        _showMessage(AppLocalizations.of(context).scannerCaptureFailed);
      }
      return null;
    }
  }

  Future<FreshnessResult?> _predictLocally(
    Uint8List bytes, {
    required bool announceFailure,
  }) async {
    try {
      final model = await FreshnessModel.load();
      final result = await model.score(bytes);
      if (mounted) setState(() => _result = result);
      return result;
    } catch (_) {
      // Naming the exception would put a Dart stack trace in front of someone
      // standing at a market stall.
      if (mounted && announceFailure) {
        _showMessage(AppLocalizations.of(context).scannerLocalAiFailed);
      }
      return null;
    }
  }

  /// What the on-device pass has to say, in the buyer's own terms.
  ///
  /// No number when the model declined to give one: a score it reached by
  /// guessing reads exactly like one it measured.
  String _resultText(AppLocalizations l10n, FreshnessResult result) {
    if (!result.isFood) return l10n.freshnessModeDeviceNotFood;
    if (result.tooFar) return l10n.freshnessModeDeviceTooFar;
    final label = result.freshness == 'FRESH'
        ? l10n.freshnessCategoryFresh
        : l10n.freshnessCategorySpoiled;
    final produce = result.detectedProduce;
    final prefix = produce == null
        ? label
        : '${produceDisplayName(produce, languageCode: l10n.localeName)} · $label';
    return '$prefix · ${result.score.toStringAsFixed(1)}/10\n'
        '${l10n.scannerConfidenceValue((result.confidence * 100).toStringAsFixed(1))}';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  /// Sends the captured photo and on-device ONNX score to the server to be
  /// compared against the pledge named by the scanned code.
  Future<void> _sendBuyerCheck(
    Uint8List bytes,
    FreshnessResult localResult,
  ) async {
    final bundle = _bundle;
    final repositories = AppRepositories.instance;
    final remote = repositories.pledges.remote;
    if (bundle == null || remote == null) return;

    final l10n = AppLocalizations.of(context);
    try {
      final result = await remote.buyerCheck(
        bytes: bytes,
        pledgeId: bundle.pledgeId,
        bundleId: bundle.bundleId,
        bundleToken: bundle.raw,
        actualScore: localResult.score,
        actualCategory:
            localResult.freshness == 'FRESH' ? 'fresh' : 'spoiled',
        actualConfidence: localResult.confidence,
        scoreSource: 'onnx_mobile',
      );
      repositories.buyerChecks.setResult(
        BuyerCheckResult.fromJson(result),
        productId: result['productId']?.toString(),
      );
      if (!mounted) return;
      // The token is single use, so it cannot be reused for another photo.
      setState(() => _bundle = null);
      await _pushWithCameraClosed(
        () => Navigator.pushNamed(context, Routes.buyerCheckResult),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(BuyerCheckPresenter.errorMessage(error, l10n))),
      );
    }
  }

  /// Handles the close (X) button.
  ///
  /// As a tab this screen sits at the root of the navigator, so popping would
  /// tear down MainScreen and land the app on the blank cancelled-route
  /// screen. The [ScannerScreen.onClose] callback switches back to another tab
  /// instead. When opened as the pushed `scan` route there is no callback, so
  /// it pops that route safely.
  void _handleClose() {
    final onClose = widget.onClose;
    if (onClose != null) {
      onClose();
      return;
    }
    Navigator.of(context).maybePop();
  }

  @override
  void dispose() {
    _camera?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      key: const ValueKey('scanner.screen'),
      backgroundColor: Colors.black,
      body: Stack(
        key: const ValueKey('scanner.stack'),
        children: [
          Positioned.fill(
            child: _camera?.value.isInitialized == true
                // Cover rather than stretch: filling the box directly squashed
                // the preview, so what the person framed was not the shape of
                // the photo they got.
                ? FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: _camera!.value.previewSize!.height,
                      height: _camera!.value.previewSize!.width,
                      child: CameraPreview(_camera!),
                    ),
                  )
                : Center(
                    child: Text(
                      _noCamera
                          ? l10n.scannerNoCamera
                          : _cameraError ?? l10n.scannerOpeningCamera,
                      style: const TextStyle(color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                  ),
          ),
          // The controls are white on whatever the camera happens to see. Over
          // a pale crate of produce the title and hints disappeared entirely.
          const Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black54, Colors.black26, Colors.black87],
                    stops: [0, 0.35, 1],
                  ),
                ),
              ),
            ),
          ),
          ScannerBody(
            verifying: _verifying,
            bottomContentInset: widget.bottomContentInset,
            onCapture: _captureAndCheck,
            onAnalyseOnDevice: _captureAndAnalyse,
            onScanCode: _scanCode,
            scannedBundleId: _bundle?.bundleId,
          ),
          Positioned(
            // Was a hardcoded 64: on a phone with a taller status bar or a
            // display cutout the controls crept under the system chrome.
            top: MediaQuery.of(context).padding.top + 8,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: _handleClose,
                  color: Colors.white,
                  tooltip: l10n.a11yCloseCamera,
                  icon: const Icon(Icons.close),
                ),
                if (_bundle != null && _bundle!.bundleId.isNotEmpty)
                  ActionChip(
                    avatar: const Icon(
                      Icons.receipt_long_outlined,
                      size: 16,
                      color: Colors.white,
                    ),
                    label: Text(
                      Localizations.localeOf(context).languageCode == 'en'
                          ? 'View lot ${_bundle!.bundleId}'
                          : 'Xem lô ${_bundle!.bundleId}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    backgroundColor: Colors.black54,
                    side: const BorderSide(color: Colors.white38),
                    onPressed: () =>
                        _pushWithCameraClosed(() => _openLot(_bundle!.bundleId)),
                  ),
                IconButton(
                  onPressed: _camera?.value.isInitialized == true
                      ? () => _camera!.setFlashMode(
                          _camera!.value.flashMode == FlashMode.off
                              ? FlashMode.torch
                              : FlashMode.off,
                        )
                      : null,
                  color: Colors.white,
                  tooltip: l10n.a11yToggleFlash,
                  icon: const Icon(Icons.flash_on),
                ),
              ],
            ),
          ),
          if (_result case final result?)
            Positioned(
              left: 24,
              right: 24,
              bottom: 24 + widget.bottomContentInset,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    _resultText(l10n, result),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
