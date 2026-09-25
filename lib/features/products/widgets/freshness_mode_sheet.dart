import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:vngrocery/core/services/food_ai_service.dart';
import 'package:vngrocery/l10n/app_localizations.dart';
import 'package:vngrocery/theme/app_colors.dart';
import 'package:vngrocery/theme/app_palette.dart';

/// Where the score in a freshness report came from.
///
/// The server stores the two apart: it re-scores both, but only a device score
/// is worth comparing against its own pass. Guessing this from the payload
/// would let a hand-dragged slider be treated as a measurement.
enum FreshnessScoreMode { manual, device }

/// What the on-device model said about one photo, already translated into the
/// vocabulary the report uses.
class DeviceFreshnessScore {
  final double score;
  final String category;
  final double confidence;

  const DeviceFreshnessScore({
    required this.score,
    required this.category,
    required this.confidence,
  });

  /// Turns a model verdict into a starting point for the report.
  ///
  /// The model answers in three classes and the report is a 0-10 scale, so the
  /// number here is the middle of the band the class describes, not a
  /// measurement. It is a starting point the reporter can still move, and the
  /// model's own confidence rides along so the server can weigh it.
  static DeviceFreshnessScore? fromResult(FoodAiResult result) {
    return switch (result.freshness) {
      'FRESH' => DeviceFreshnessScore(
        score: 8.5,
        category: 'fresh',
        confidence: result.freshnessConfidence ?? 0,
      ),
      // Nothing in the report vocabulary means "half fresh"; wilted is the
      // closest of the four a buyer can pick.
      'HALF-FRESH' => DeviceFreshnessScore(
        score: 5,
        category: 'wilted',
        confidence: result.freshnessConfidence ?? 0,
      ),
      'SPOILED' => DeviceFreshnessScore(
        score: 2,
        category: 'spoiled',
        confidence: result.freshnessConfidence ?? 0,
      ),
      // A class this build does not know is not turned into a number. An
      // invented score is worse than asking the person to look at the produce.
      _ => null,
    };
  }
}

/// Asks how the photo should be scored before the report form opens.
///
/// Two modes, both of which end at the same place: the report goes into the
/// server's review queue and an AI pass re-scores it there before anything is
/// anchored. The difference is only whether a model ran on the phone first.
class FreshnessModeSheet extends StatefulWidget {
  final Uint8List photo;

  const FreshnessModeSheet({super.key, required this.photo});

  /// Returns the chosen mode with the device verdict when there is one, or
  /// null if the reporter backed out.
  static Future<(FreshnessScoreMode, DeviceFreshnessScore?)?> show(
    BuildContext context, {
    required Uint8List photo,
  }) {
    return showModalBottomSheet<(FreshnessScoreMode, DeviceFreshnessScore?)>(
      context: context,
      isScrollControlled: true,
      builder: (_) => FreshnessModeSheet(photo: photo),
    );
  }

  @override
  State<FreshnessModeSheet> createState() => _FreshnessModeSheetState();
}

class _FreshnessModeSheetState extends State<FreshnessModeSheet> {
  bool _running = false;
  String _failure = '';

  Future<void> _runOnDevice() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _running = true;
      _failure = '';
    });
    DeviceFreshnessScore? verdict;
    try {
      verdict = DeviceFreshnessScore.fromResult(
        await FoodAiService.instance.predict(widget.photo),
      );
    } catch (_) {
      // The weights this build ships are graph-only shells, so this is the
      // ordinary path on most devices rather than an exceptional one. Say so
      // and let the person score it by hand; the server still re-checks it.
      verdict = null;
    }
    if (!mounted) return;
    if (verdict == null) {
      setState(() {
        _running = false;
        _failure = l10n.freshnessModeDeviceUnavailable;
      });
      return;
    }
    Navigator.of(context).pop((FreshnessScoreMode.device, verdict));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.freshnessModeTitle,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(
              widget.photo,
              height: 120,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 16),
          if (_failure.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: palette.warningBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _failure,
                style: TextStyle(fontSize: 12, color: palette.warnInk),
              ),
            ),
            const SizedBox(height: 12),
          ],
          _ModeTile(
            icon: Icons.memory,
            title: l10n.freshnessModeDevice,
            body: _running
                ? l10n.freshnessModeDeviceRunning
                : l10n.freshnessModeDeviceHint,
            busy: _running,
            onTap: _running ? null : _runOnDevice,
          ),
          const SizedBox(height: 10),
          _ModeTile(
            icon: Icons.tune,
            title: l10n.freshnessModeManual,
            body: l10n.freshnessModeManualHint,
            onTap: _running
                ? null
                : () => Navigator.of(
                    context,
                  ).pop((FreshnessScoreMode.manual, null)),
          ),
        ],
      ),
    );
  }
}

class _ModeTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final bool busy;
  final VoidCallback? onTap;

  const _ModeTile({
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: palette.border),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: palette.positiveBg,
              child: busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(icon, color: AppColors.primaryGreen),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    body,
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
