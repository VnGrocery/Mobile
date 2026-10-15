import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';
import 'package:image/image.dart' as img;

/// The on-device freshness model, ported from the `freshness_app` test harness.
///
/// It replaced a router plus four expert graphs. Those shipped without their
/// weight sidecars, so every prediction threw and the AI button could not work
/// on any build; this is one self-contained graph that runs.
///
/// The class order is the one ImageFolder produced during training, and
/// `Model/export_onnx.py` asserts this exact list, so it cannot drift while
/// the app still runs.
const classes = ['FRESH', 'NOT_FOOD', 'SPOILED'];

/// NOT_FOOD deliberately has no anchor: it is not a point on the fresh-spoiled
/// scale, so any score given to it would be invented. Its probability mass is
/// dropped and what is left is renormalised.
const anchors = <String, double>{'FRESH': 10.0, 'SPOILED': 1.0};

/// Above this, treat the photo as not being food at all.
const notFoodThreshold = 0.5;

/// How many of the ten views must still read as food before a score is given.
///
/// Measured with `Model/scripts/check_framing.py`, pasting genuinely spoiled
/// produce onto real backgrounds: fruit filling 90% of the frame scores 1.25
/// (correct), at 40% it scores 4.55, at 25% it scores 5.01 - but a FRESH photo
/// at 25% also scores 5.59. Below roughly 40% of the frame, fresh and spoiled
/// both collapse towards 5: the model has run out of information and is
/// guessing. Jogging the frame while changing nothing else moves the score by
/// 0.33 at 90% and by 2.38 at 40% (worst case 5.06).
///
/// The number of views still reading as food measures object size without
/// costing another pass: 9.2/10 at 90% coverage, 2.0 at 40%. Across 228 real
/// validation photos none fell below 5 views, so a threshold of 6 wrongly
/// blocks 0.9%.
///
/// Must match MIN_FOOD_VIEWS in `Model/predict.py`; `export_onnx.py` asserts it.
const minFoodViews = 6;

const _inputSize = 224;
const _grid = 3;
const _fraction = 0.55;
const _mean = [0.485, 0.456, 0.406];
const _std = [0.229, 0.224, 0.225];

class RegionScore {
  const RegionScore(this.name, this.score, this.spoiled, this.notFood);

  final String name;

  /// null when all the probability mass fell on NOT_FOOD - nothing to score.
  final double? score;
  final double spoiled;
  final double notFood;

  bool get isFood => score != null && notFood <= notFoodThreshold;
}

class FreshnessResult {
  const FreshnessResult({required this.regions, required this.elapsed});

  final List<RegionScore> regions;
  final Duration elapsed;

  /// Decided on the FULL frame. A single tile often catches table or paper
  /// behind the produce and reads NOT_FOOD on its own, even when the whole
  /// photo is one tomato.
  RegionScore get whole => regions.first;
  bool get isFood => whole.notFood <= notFoodThreshold;
  double get notFood => whole.notFood;

  int get foodViews => regions.where((region) => region.isFood).length;

  /// The object is too small in the frame - the score would be a guess, so it
  /// is not offered.
  bool get tooFar => isFood && foodViews < minFoodViews;

  RegionScore get worst => worstRegion(regions);
  double get score => worst.score ?? 0;
  double get wholeImageScore => whole.score ?? 0;
  String get freshness => isFood ? freshnessFor(score) : 'NOT_FOOD';

  /// How much of the deciding region's mass sits on the class [freshness]
  /// names, which is what the report sends the server as a confidence.
  ///
  /// Read back out of the score rather than carried alongside it: the score is
  /// the expectation over the two anchors, so the fresh mass is the only
  /// unknown in it and the two numbers cannot disagree.
  double get confidence {
    final freshMass = ((score - 1) / 9).clamp(0.0, 1.0);
    return freshness == 'FRESH' ? freshMass : 1 - freshMass;
  }
}

/// The views to score: the whole image plus an overlapping 3x3 grid.
///
/// Scoring only the whole frame lets the rest of the produce dilute one small
/// rotten patch - measured on a photo of rotting napa cabbage, the full frame
/// scored 8.5/10 while the rotten patch alone scored SPOILED. At a market,
/// spoiled goods are almost always spoiled in one spot, so it has to look
/// close.
List<(String, img.Image)> _views(img.Image image) {
  final views = [('full', image)];
  final tileWidth = (image.width * _fraction).toInt();
  final tileHeight = (image.height * _fraction).toInt();
  for (var row = 0; row < _grid; row++) {
    for (var column = 0; column < _grid; column++) {
      views.add((
        'r${row}c$column',
        img.copyCrop(
          image,
          x: (column * (image.width - tileWidth) / (_grid - 1)).round(),
          y: (row * (image.height - tileHeight) / (_grid - 1)).round(),
          width: tileWidth,
          height: tileHeight,
        ),
      ));
    }
  }
  return views;
}

/// Image bytes -> a flat [views, 3, 224, 224] tensor. Runs in its own isolate.
///
/// getBytes once and then index, rather than getPixel per point: ten views are
/// 1.5 million points, and that many getPixel calls froze the UI for seconds.
(int, Float32List) _preprocess(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) throw StateError('Cannot decode image');
  final views = _views(decoded);
  const plane = _inputSize * _inputSize;
  final tensor = Float32List(views.length * 3 * plane);
  for (var v = 0; v < views.length; v++) {
    final resized = img.copyResize(
      views[v].$2,
      width: _inputSize,
      height: _inputSize,
    );
    final rgb = resized.getBytes(order: img.ChannelOrder.rgb);
    final base = v * 3 * plane;
    for (var pixel = 0; pixel < plane; pixel++) {
      for (var channel = 0; channel < 3; channel++) {
        tensor[base + channel * plane + pixel] =
            (rgb[pixel * 3 + channel] / 255.0 - _mean[channel]) / _std[channel];
      }
    }
  }
  return (views.length, tensor);
}

/// View names in the order [_views] produces them.
final regionNames = [
  'full',
  for (var r = 0; r < _grid; r++)
    for (var c = 0; c < _grid; c++) 'r${r}c$c',
];

/// Flat [view * class] logits -> a 1-10 score per view.
///
/// The score is the expectation over [anchors] (FRESH 10, SPOILED 1) rather
/// than an argmax: argmax gives three discrete values, the expectation gives a
/// continuous range, so "slightly off" stays distinguishable from "rotten".
/// NOT_FOOD mass is dropped before the expectation is taken.
List<RegionScore> regionScores(List<double> logits) {
  final spoiledIndex = classes.indexOf('SPOILED');
  final notFoodIndex = classes.indexOf('NOT_FOOD');
  final count = logits.length ~/ classes.length;
  return [
    for (var v = 0; v < count; v++)
      () {
        final probabilities = _softmax(
          logits.sublist(v * classes.length, (v + 1) * classes.length),
        );
        var weighted = 0.0;
        var mass = 0.0;
        for (var c = 0; c < classes.length; c++) {
          final anchor = anchors[classes[c]];
          if (anchor == null) continue;
          weighted += probabilities[c] * anchor;
          mass += probabilities[c];
        }
        return RegionScore(
          v < regionNames.length ? regionNames[v] : 'v$v',
          mass > 0 ? weighted / mass : null,
          probabilities[spoiledIndex],
          notFoodIndex >= 0 ? probabilities[notFoodIndex] : 0.0,
        );
      }(),
  ];
}

/// The view that decides the final score: the SECOND worst of those still
/// reading as food.
///
/// Measured on 120 fresh photos plus 120 with a spoiled patch composited in:
/// taking the minimum catches 94% of the patches but misreports 24% of the
/// fresh photos - an app that calls good vegetables rotten one time in four is
/// not believed. The views overlap, so a real patch lands in two or more of
/// them while noise lands in one; the second worst catches 82% and misreports
/// only 11%.
///
/// Views reading NOT_FOOD are dropped: the small ones often catch table or
/// paper rather than produce.
RegionScore worstRegion(List<RegionScore> regions) {
  final usable = regions.where((region) => region.isFood).toList();
  final ranked = (usable.isEmpty ? [regions.first] : usable)
    ..sort((a, b) => (a.score ?? 0).compareTo(b.score ?? 0));
  return ranked[ranked.length > 1 ? 1 : 0];
}

/// The class whose anchor sits nearest the score.
String freshnessFor(double score) {
  var best = anchors.keys.first;
  var gap = double.infinity;
  anchors.forEach((name, anchor) {
    if ((anchor - score).abs() < gap) {
      gap = (anchor - score).abs();
      best = name;
    }
  });
  return best;
}

List<double> _softmax(List<double> values) {
  final largest = values.reduce(math.max);
  final exponentials = values.map((v) => math.exp(v - largest)).toList();
  final total = exponentials.reduce((a, b) => a + b);
  return exponentials.map((v) => v / total).toList();
}

class FreshnessModel {
  FreshnessModel._(this._session);

  static FreshnessModel? _instance;
  final OrtSession _session;

  /// Loaded once per process: the session is a few hundred milliseconds of
  /// setup and the scanner opens it on every capture.
  static Future<FreshnessModel> load() async {
    return _instance ??= FreshnessModel._(
      await OnnxRuntime().createSessionFromAsset(
        'assets/models/freshness.onnx',
        options: OrtSessionOptions(),
      ),
    );
  }

  Future<FreshnessResult> score(Uint8List bytes) async {
    final started = DateTime.now();
    final (count, tensor) = await compute(_preprocess, bytes);

    final value = await OrtValue.fromList(tensor, [
      count,
      3,
      _inputSize,
      _inputSize,
    ]);
    final outputs = await _session.run({'image': value});
    await value.dispose();
    final output = outputs[_session.outputNames.first];
    if (output == null) throw StateError('ONNX output is missing');
    final logits = (await output.asFlattenedList())
        .map((item) => (item as num).toDouble())
        .toList();
    await output.dispose();

    return FreshnessResult(
      regions: regionScores(logits),
      elapsed: DateTime.now().difference(started),
    );
  }
}
