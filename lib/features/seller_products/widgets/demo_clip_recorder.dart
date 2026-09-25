import 'dart:async';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import 'package:vngrocery/core/services/camera_devices.dart';
import 'package:vngrocery/l10n/app_localizations.dart';
import 'package:vngrocery/theme/app_colors.dart';

/// What a finished recording hands back.
class RecordedClip {
  final Uint8List bytes;
  final String filename;
  final int durationSec;

  const RecordedClip({
    required this.bytes,
    required this.filename,
    required this.durationSec,
  });
}

/// Records a short demo clip of the goods.
///
/// Separate from [CameraCaptureScreen] rather than a mode on it: that screen
/// feeds every freshness score, pledge and buyer check in the system, and a
/// video branch inside it would put the app's most important path one bug away
/// from a recording flag.
class DemoClipRecorderScreen extends StatefulWidget {
  /// Recording stops itself here. A seller filming their whole morning would
  /// hit the server's 50 MB limit and lose the take.
  static const maxSeconds = 30;

  const DemoClipRecorderScreen({super.key});

  @override
  State<DemoClipRecorderScreen> createState() => _DemoClipRecorderScreenState();
}

class _DemoClipRecorderScreenState extends State<DemoClipRecorderScreen> {
  CameraController? _camera;
  Timer? _ticker;
  String? _error;
  int _elapsed = 0;
  bool _recording = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    try {
      final cameras = await cachedCameras();
      if (cameras.isEmpty) {
        if (mounted) setState(() => _error = 'no_camera');
        return;
      }
      // Audio on, unlike the photo screen: a seller talking over the clip is
      // most of what makes it worth watching.
      final controller = CameraController(
        cameras.first,
        ResolutionPreset.medium,
        enableAudio: true,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _camera = controller);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _camera?.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final camera = _camera;
    if (camera == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await camera.startVideoRecording();
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() => _elapsed++);
        if (_elapsed >= DemoClipRecorderScreen.maxSeconds) _stop();
      });
      setState(() {
        _recording = true;
        _busy = false;
        _elapsed = 0;
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = error.toString();
        });
      }
    }
  }

  Future<void> _stop() async {
    final camera = _camera;
    if (camera == null || !_recording) return;
    _ticker?.cancel();
    setState(() => _busy = true);
    try {
      final file = await camera.stopVideoRecording();
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      Navigator.pop(
        context,
        RecordedClip(
          bytes: bytes,
          // The plugin names the file by platform, and the server picks the
          // content type off the extension when the browser does not send one.
          filename: file.name.contains('.') ? file.name : 'demo.mp4',
          durationSec: _elapsed,
        ),
      );
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _recording = false;
          _error = error.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final camera = _camera;
    final ready = camera != null && camera.value.isInitialized;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(l10n.sellerClipRecordTitle),
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: _error != null
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.sellerClipRecordFailed,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white),
                      ),
                    )
                  : ready
                  ? CameraPreview(camera)
                  : const CircularProgressIndicator(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  _recording
                      ? l10n.sellerClipRecordElapsed(
                          _elapsed,
                          DemoClipRecorderScreen.maxSeconds,
                        )
                      : l10n.sellerClipRecordHint(
                          DemoClipRecorderScreen.maxSeconds,
                        ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  key: const ValueKey('demo_clip.toggle'),
                  onPressed: !ready || _busy
                      ? null
                      : (_recording ? _stop : _start),
                  style: FilledButton.styleFrom(
                    backgroundColor: _recording
                        ? AppColors.priceRed
                        : AppColors.primaryGreen,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: Icon(_recording ? Icons.stop : Icons.videocam),
                  label: Text(
                    _recording
                        ? l10n.sellerClipRecordStop
                        : l10n.sellerClipRecordStart,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
