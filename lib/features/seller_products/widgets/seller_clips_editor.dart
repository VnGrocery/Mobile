import 'package:flutter/material.dart';

import 'package:vngrocery/data/models.dart';
import 'package:vngrocery/features/products/widgets/product_media_clips.dart';
import 'package:vngrocery/features/seller_products/widgets/demo_clip_recorder.dart';
import 'package:vngrocery/l10n/app_localizations.dart';
import 'package:vngrocery/theme/app_palette.dart';

/// Lists the demo clips on a listing and lets the seller record another.
///
/// Uploading happens here, not on save: a clip that failed to reach the server
/// must not take the rest of the form down with it, and the seller finds out
/// while they can still retry rather than after pressing publish.
class SellerClipsEditor extends StatefulWidget {
  final List<MediaRef> initialVideos;
  final List<MediaRef> initialAudios;

  /// Records and stores the clip. Returns null when the upload failed.
  final Future<MediaRef?> Function(RecordedClip clip) onRecord;

  final void Function(List<MediaRef> videos, List<MediaRef> audios) onChanged;

  const SellerClipsEditor({
    super.key,
    required this.initialVideos,
    required this.initialAudios,
    required this.onRecord,
    required this.onChanged,
  });

  @override
  State<SellerClipsEditor> createState() => _SellerClipsEditorState();
}

class _SellerClipsEditorState extends State<SellerClipsEditor> {
  late final List<MediaRef> _videos = List.of(widget.initialVideos);
  late final List<MediaRef> _audios = List.of(widget.initialAudios);
  bool _busy = false;
  bool _failed = false;

  Future<void> _record() async {
    final recorded = await Navigator.push<RecordedClip>(
      context,
      MaterialPageRoute(builder: (_) => const DemoClipRecorderScreen()),
    );
    if (recorded == null || !mounted) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    final stored = await widget.onRecord(recorded);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _failed = stored == null;
      if (stored != null) {
        // The recorder only makes video. Audio-only clips arrive from the
        // admin console, and both lists are shown here so a seller can remove
        // one they did not make.
        _videos.add(stored);
      }
    });
    widget.onChanged(_videos, _audios);
  }

  void _removeVideo(int index) {
    setState(() => _videos.removeAt(index));
    widget.onChanged(_videos, _audios);
  }

  void _removeAudio(int index) {
    setState(() => _audios.removeAt(index));
    widget.onChanged(_videos, _audios);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.sellerClipsTitle,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.sellerClipsHint,
          style: TextStyle(fontSize: 12, color: palette.textSecondary),
        ),
        const SizedBox(height: 8),
        for (final (index, clip) in _videos.indexed)
          _ClipRow(
            clip: clip,
            icon: Icons.videocam,
            onRemove: () => _removeVideo(index),
          ),
        for (final (index, clip) in _audios.indexed)
          _ClipRow(
            clip: clip,
            icon: Icons.volume_up,
            onRemove: () => _removeAudio(index),
          ),
        if (_failed)
          Text(
            l10n.sellerClipUploadFailed,
            style: const TextStyle(fontSize: 12, color: Colors.red),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const ValueKey('seller_clips.record'),
            onPressed: _busy ? null : _record,
            icon: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.videocam, size: 20),
            label: Text(l10n.sellerClipsAdd),
          ),
        ),
      ],
    );
  }
}

class _ClipRow extends StatelessWidget {
  final MediaRef clip;
  final IconData icon;
  final VoidCallback onRemove;

  const _ClipRow({
    required this.clip,
    required this.icon,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final duration = ProductMediaClips.durationLabel(clip.durationSec);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: Icon(icon, size: 20),
      title: Text(
        clip.title.isNotEmpty ? clip.title : l10n.productMediaVideo,
        style: const TextStyle(fontSize: 14),
      ),
      subtitle: duration.isEmpty ? null : Text(duration),
      trailing: IconButton(
        onPressed: onRemove,
        tooltip: l10n.sellerClipsRemove,
        icon: const Icon(Icons.close, size: 20),
      ),
    );
  }
}
