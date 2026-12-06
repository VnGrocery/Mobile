import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'package:vngrocery/core/utils/media_url.dart';
import 'package:vngrocery/data/models.dart';
import 'package:vngrocery/l10n/app_localizations.dart';
import 'package:vngrocery/theme/app_colors.dart';
import 'package:vngrocery/theme/app_palette.dart';

/// The seller's demo clips, video and audio together.
///
/// Nothing is fetched until the reader presses play. A product page that
/// opened four videos at once would spend a buyer's mobile data on clips they
/// never asked for.
class ProductMediaClips extends StatelessWidget {
  final List<MediaRef> videos;
  final List<MediaRef> audios;

  const ProductMediaClips({
    super.key,
    this.videos = const [],
    this.audios = const [],
  });

  /// mm:ss, or empty when the server did not record a duration.
  static String durationLabel(int seconds) {
    if (seconds <= 0) return '';
    final minutes = seconds ~/ 60;
    return '$minutes:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final clips = [
      for (final clip in videos)
        if (clip.url.isNotEmpty) (clip, true),
      for (final clip in audios)
        if (clip.url.isNotEmpty) (clip, false),
    ];
    if (clips.isEmpty) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.productMediaTitle,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        for (final (clip, isVideo) in clips) ...[
          _ClipTile(clip: clip, isVideo: isVideo),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _ClipTile extends StatefulWidget {
  final MediaRef clip;
  final bool isVideo;

  const _ClipTile({required this.clip, required this.isVideo});

  @override
  State<_ClipTile> createState() => _ClipTileState();
}

class _ClipTileState extends State<_ClipTile> {
  VideoPlayerController? _controller;
  bool _loading = false;
  bool _failed = false;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    final controller = _controller;
    if (controller != null) {
      controller.value.isPlaying
          ? await controller.pause()
          : await controller.play();
      return;
    }
    setState(() {
      _loading = true;
      _failed = false;
    });
    final resolvedUrl = resolveMediaUrl(widget.clip.url) ?? widget.clip.url;
    final next = VideoPlayerController.networkUrl(Uri.parse(resolvedUrl));
    try {
      await next.initialize();
      // The tile can be gone by the time a slow clip finishes loading, and a
      // controller nobody disposes keeps the decoder open.
      if (!mounted) {
        await next.dispose();
        return;
      }
      next.addListener(() {
        if (mounted) setState(() {});
      });
      await next.play();
      setState(() {
        _controller = next;
        _loading = false;
      });
    } catch (_) {
      await next.dispose();
      // The clip may be missing from the gateway, or a codec this phone does
      // not have. Either way the reader gets one honest line, not a spinner
      // that never ends.
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final controller = _controller;
    final playing = controller?.value.isPlaying ?? false;
    final duration = ProductMediaClips.durationLabel(widget.clip.durationSec);
    final title = widget.clip.title.isNotEmpty
        ? widget.clip.title
        : (widget.isVideo ? l10n.productMediaVideo : l10n.productMediaAudio);

    return Container(
      decoration: BoxDecoration(
        color: palette.mutedSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.isVideo && controller != null)
            AspectRatio(
              aspectRatio: controller.value.aspectRatio,
              child: VideoPlayer(controller),
            ),
          if (controller != null)
            VideoProgressIndicator(
              controller,
              allowScrubbing: true,
              colors: const VideoProgressColors(
                playedColor: AppColors.primaryGreen,
              ),
            ),
          ListTile(
            leading: _loading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    playing
                        ? Icons.pause_circle_filled
                        : (widget.isVideo
                              ? Icons.play_circle_fill
                              : Icons.volume_up),
                    color: AppColors.primaryGreen,
                    size: 32,
                  ),
            title: Text(title, style: const TextStyle(fontSize: 14)),
            subtitle: _failed
                ? Text(
                    l10n.productMediaUnavailable,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.warningText,
                    ),
                  )
                : (duration.isEmpty
                      ? null
                      : Text(
                          duration,
                          style: TextStyle(
                            fontSize: 12,
                            color: palette.textSecondary,
                          ),
                        )),
            onTap: _loading ? null : _toggle,
          ),
        ],
      ),
    );
  }
}
