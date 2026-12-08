import 'dart:collection';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

/// Legacy 3-class order preserved for [regionScores] unit-test compatibility.
const classes = ['FRESH', 'NOT_FOOD', 'SPOILED'];

/// Continuous 1-10 freshness scale anchors: Rotten/Spoiled -> 1.0, Fresh -> 10.0.
const anchors = <String, double>{'FRESH': 10.0, 'SPOILED': 1.0};

/// Above this [RegionScore.notFood] threshold, a region is treated as non-food.
const notFoodThreshold = 0.5;

/// Minimum food views required by legacy grid-based [FreshnessResult] constructors.
const minFoodViews = 6;

/// Stage-1 YOLO11l detector asset and class mapping (`detector/export_info.json`).
const detectorAssetPath = 'assets/models/detector/yolo11l_final.onnx';
const modelsReleaseTag = 'models-v1.0.0';
const modelsReleaseBaseUrl =
    'https://github.com/VnGrocery/Mobile/releases/download/$modelsReleaseTag';
const detectorInputSize = 640;
const detectorConfThreshold = 0.25;
const detectorNmsIouThreshold = 0.45;

/// Minimum framing constraints (`Bao_cao.docx` ROI spec: >= 24px and >= 2% frame area).
const minRoiSidePixels = 24.0;
const minProduceAreaFraction = 0.02;
const roiMarginFraction = 0.03;
const maxDetectionsToClassify = 6;

/// Stage-2 MobileNetV3-Large per-produce classifier specs (`*_mobilenet_v3_large.json`).
const classifierInputSize = 224;
const letterboxPadRgb = 114;
const classifierContrastFactor = 1.2;
const classifierSharpenFactor = 1.3;

const produceClasses = <String>[
  'apple',
  'banana',
  'bellpepper',
  'carrot',
  'cucumber',
  'mango',
  'orange',
  'potato',
  'strawberry',
  'tomato',
];

const _produceLabelsVi = <String, String>{
  'apple': 'Táo',
  'banana': 'Chuối',
  'bellpepper': 'Ớt chuông',
  'carrot': 'Cà rốt',
  'cucumber': 'Dưa chuột',
  'mango': 'Xoài',
  'orange': 'Cam',
  'potato': 'Khoai tây',
  'strawberry': 'Dâu tây',
  'tomato': 'Cà chua',
};

const _produceLabelsEn = <String, String>{
  'apple': 'Apple',
  'banana': 'Banana',
  'bellpepper': 'Bell pepper',
  'carrot': 'Carrot',
  'cucumber': 'Cucumber',
  'mango': 'Mango',
  'orange': 'Orange',
  'potato': 'Potato',
  'strawberry': 'Strawberry',
  'tomato': 'Tomato',
};

String produceDisplayName(String produce, {String languageCode = 'vi'}) {
  final key = produce.trim().toLowerCase();
  if (languageCode == 'en') {
    return _produceLabelsEn[key] ?? produce;
  }
  return _produceLabelsVi[key] ?? produce;
}

String classifierAssetPath(String produce) {
  final key = produce.trim().toLowerCase();
  if (!produceClasses.contains(key)) {
    throw ArgumentError.value(produce, 'produce', 'Unsupported produce class');
  }
  return 'assets/models/classifiers/mobilenet_v3_large/$key/${key}_mobilenet_v3_large.onnx';
}

const _grid = 3;
const _maxWorkingImageSide = 1600;
const _mean = [0.485, 0.456, 0.406];
const _std = [0.229, 0.224, 0.225];

/// Raw bounding box predicted by Stage-1 YOLO11l in oriented working-image pixels.
class YoloBox {
  const YoloBox({
    required this.classIndex,
    required this.produce,
    required this.confidence,
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.imageWidth,
    required this.imageHeight,
  });

  final int classIndex;
  final String produce;
  final double confidence;
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final int imageWidth;
  final int imageHeight;

  double get width => math.max(0.0, x2 - x1);
  double get height => math.max(0.0, y2 - y1);

  double get areaFraction {
    final total = imageWidth * imageHeight;
    if (total <= 0) return 0.0;
    return (width * height) / total;
  }

  bool get meetsFramingMinimum =>
      width >= minRoiSidePixels &&
      height >= minRoiSidePixels &&
      areaFraction >= minProduceAreaFraction;
}

/// Scored produce item after Stage-1 YOLO11l detection + Stage-2 MobileNetV3-Large classification.
class ProduceDetection {
  const ProduceDetection({
    required this.produce,
    required this.detectionConfidence,
    required this.boundingBox,
    required this.areaFraction,
    required this.freshProbability,
    required this.rottenProbability,
  });

  final String produce;
  final double detectionConfidence;

  /// `[x1, y1, x2, y2]` in working-image pixel coordinates.
  final List<double> boundingBox;
  final double areaFraction;
  final double freshProbability;
  final double rottenProbability;

  /// Continuous 1.0-10.0 score mapped from `P(fresh)` between Rotten (1.0) and Fresh (10.0).
  double get score => 1.0 + 9.0 * freshProbability.clamp(0.0, 1.0);

  String get freshness => freshnessFor(score);

  double get confidence =>
      freshness == 'FRESH' ? freshProbability : rottenProbability;
}

class RegionScore {
  const RegionScore(this.name, this.score, this.spoiled, this.notFood);

  final String name;

  /// null when all probability mass fell on NOT_FOOD - nothing to score.
  final double? score;
  final double spoiled;
  final double notFood;

  bool get isFood => score != null && notFood <= notFoodThreshold;
}

class FreshnessResult {
  const FreshnessResult({
    required this.regions,
    required this.elapsed,
    this.detections = const [],
    String? detectedProduce,
    bool? isFoodOverride,
    bool? tooFarOverride,
  }) : _detectedProduce = detectedProduce,
       _isFoodOverride = isFoodOverride,
       _tooFarOverride = tooFarOverride;

  factory FreshnessResult.fromPipeline({
    required List<ProduceDetection> detections,
    required double maxRawDetectionConfidence,
    required Duration elapsed,
    String? fallbackProduce,
    required bool sawProduceTooFar,
  }) {
    if (detections.isEmpty) {
      if (sawProduceTooFar) {
        return FreshnessResult(
          regions: [
            RegionScore(
              'full',
              null,
              0.0,
              (1.0 - maxRawDetectionConfidence).clamp(0.0, 0.49),
            ),
          ],
          elapsed: elapsed,
          detectedProduce: fallbackProduce,
          isFoodOverride: true,
          tooFarOverride: true,
        );
      }
      return FreshnessResult(
        regions: [
          RegionScore(
            'full',
            null,
            0.0,
            (1.0 - maxRawDetectionConfidence).clamp(0.51, 1.0),
          ),
        ],
        elapsed: elapsed,
        isFoodOverride: false,
        tooFarOverride: false,
      );
    }

    return FreshnessResult(
      regions: [
        for (var i = 0; i < detections.length; i++)
          RegionScore(
            '${detections[i].produce}#${i + 1}',
            detections[i].score,
            detections[i].rottenProbability,
            (1.0 - detections[i].detectionConfidence).clamp(0.0, 0.49),
          ),
      ],
      detections: detections,
      detectedProduce: _worstDetection(detections).produce,
      elapsed: elapsed,
      isFoodOverride: true,
      tooFarOverride: false,
    );
  }

  final List<RegionScore> regions;
  final List<ProduceDetection> detections;
  final Duration elapsed;
  final String? _detectedProduce;
  final bool? _isFoodOverride;
  final bool? _tooFarOverride;

  /// Produce type identified by YOLO11l (e.g. `'apple'`, `'carrot'`, `'tomato'`), if any.
  String? get detectedProduce =>
      _detectedProduce ??
      (detections.isNotEmpty ? decidingDetection!.produce : null);

  ProduceDetection? get decidingDetection =>
      detections.isEmpty ? null : _worstDetection(detections);

  RegionScore get whole => regions.first;

  bool get isFood => _isFoodOverride ?? (whole.notFood <= notFoodThreshold);

  double get notFood => whole.notFood;

  int get foodViews => regions.where((region) => region.isFood).length;

  /// True when produce was detected in the photo, but its bounding box is too
  /// small in the frame to classify reliably.
  bool get tooFar =>
      _tooFarOverride ?? (isFood && foodViews < minFoodViews);

  RegionScore get worst => worstRegion(regions);

  double get score {
    final deciding = decidingDetection;
    if (deciding != null) return deciding.score;
    return worst.score ?? 0;
  }

  double get wholeImageScore => whole.score ?? 0;

  String get freshness => isFood ? freshnessFor(score) : 'NOT_FOOD';

  /// Probability mass supporting [freshness], read directly from the 1-10 expectation.
  double get confidence {
    final freshMass = ((score - 1) / 9).clamp(0.0, 1.0);
    return freshness == 'FRESH' ? freshMass : 1 - freshMass;
  }

  static ProduceDetection _worstDetection(List<ProduceDetection> items) {
    var worstItem = items.first;
    for (var i = 1; i < items.length; i++) {
      if (items[i].score < worstItem.score) {
        worstItem = items[i];
      }
    }
    return worstItem;
  }
}

/// View names preserved for legacy [regionScores] callers.
final regionNames = [
  'full',
  for (var r = 0; r < _grid; r++)
    for (var c = 0; c < _grid; c++) 'r${r}c$c',
];

/// Flat `[view * class]` logits -> a 1-10 score per view (legacy 3-class helper).
List<RegionScore> regionScores(List<double> logits) {
  final spoiledIndex = classes.indexOf('SPOILED');
  final notFoodIndex = classes.indexOf('NOT_FOOD');
  final count = logits.length ~/ classes.length;
  return [
    for (var v = 0; v < count; v++)
      () {
        final probabilities = softmax(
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

/// Deciding view for legacy 10-view grid results: second worst of usable food views.
RegionScore worstRegion(List<RegionScore> regions) {
  final usable = regions.where((region) => region.isFood).toList();
  final ranked = (usable.isEmpty ? [regions.first] : usable)
    ..sort((a, b) => (a.score ?? 0).compareTo(b.score ?? 0));
  return ranked[ranked.length > 1 ? 1 : 0];
}

/// The class whose anchor sits nearest [score].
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

/// Numerically stable softmax over raw model logits.
List<double> softmax(List<double> values) {
  final largest = values.reduce(math.max);
  final exponentials = values.map((v) => math.exp(v - largest)).toList();
  final total = exponentials.reduce((a, b) => a + b);
  return exponentials.map((v) => v / total).toList();
}

/// Maps 2-class MobileNetV3-Large `[freshLogit, rottenLogit]` to `(freshProb, rottenProb)`.
(double, double) classifyFreshRottenLogits(List<double> logits) {
  if (logits.length < 2) {
    throw ArgumentError.value(logits, 'logits', 'Expected [fresh, rotten] logits');
  }
  final probs = softmax([logits[0], logits[1]]);
  return (probs[0], probs[1]);
}

/// Intersection-over-Union of two `[x1, y1, x2, y2]` boxes.
double boxIou(YoloBox a, YoloBox b) {
  final interX1 = math.max(a.x1, b.x1);
  final interY1 = math.max(a.y1, b.y1);
  final interX2 = math.min(a.x2, b.x2);
  final interY2 = math.min(a.y2, b.y2);
  final interW = math.max(0.0, interX2 - interX1);
  final interH = math.max(0.0, interY2 - interY1);
  final interArea = interW * interH;
  if (interArea <= 0.0) return 0.0;
  final unionArea = a.width * a.height + b.width * b.height - interArea;
  return unionArea > 0.0 ? interArea / unionArea : 0.0;
}

/// Decodes YOLO11l `[1, 14, 8400]` raw output tensor, un-letterboxes boxes into
/// `[imageWidth x imageHeight]` pixel coordinates, and applies greedy NMS.
///
/// Returns `(maxRawConfidence, keptBoxes)`.
(double, List<YoloBox>) parseYoloDetections({
  required List<double> rawOutput,
  required int imageWidth,
  required int imageHeight,
  required double scale,
  required int padX,
  required int padY,
  int numAnchors = 8400,
  double confThreshold = detectorConfThreshold,
  double iouThreshold = detectorNmsIouThreshold,
}) {
  final numClasses = produceClasses.length;
  final expectedLength = (4 + numClasses) * numAnchors;
  if (rawOutput.length < expectedLength) {
    throw StateError(
      'Unexpected YOLO11l output length ${rawOutput.length} (expected $expectedLength)',
    );
  }

  var maxRawConf = 0.0;
  final candidates = <YoloBox>[];

  for (var a = 0; a < numAnchors; a++) {
    var bestClass = 0;
    var bestScore = rawOutput[4 * numAnchors + a];
    for (var c = 1; c < numClasses; c++) {
      final s = rawOutput[(4 + c) * numAnchors + a];
      if (s > bestScore) {
        bestScore = s;
        bestClass = c;
      }
    }
    if (bestScore > maxRawConf) {
      maxRawConf = bestScore;
    }
    if (bestScore < confThreshold) continue;

    final cx = rawOutput[a];
    final cy = rawOutput[numAnchors + a];
    final bw = rawOutput[2 * numAnchors + a];
    final bh = rawOutput[3 * numAnchors + a];

    final x1 = ((cx - bw * 0.5 - padX) / scale).clamp(0.0, imageWidth.toDouble());
    final y1 = ((cy - bh * 0.5 - padY) / scale).clamp(0.0, imageHeight.toDouble());
    final x2 = ((cx + bw * 0.5 - padX) / scale).clamp(0.0, imageWidth.toDouble());
    final y2 = ((cy + bh * 0.5 - padY) / scale).clamp(0.0, imageHeight.toDouble());

    if ((x2 - x1) < 4.0 || (y2 - y1) < 4.0) continue;

    candidates.add(
      YoloBox(
        classIndex: bestClass,
        produce: produceClasses[bestClass],
        confidence: bestScore,
        x1: x1,
        y1: y1,
        x2: x2,
        y2: y2,
        imageWidth: imageWidth,
        imageHeight: imageHeight,
      ),
    );
  }

  candidates.sort((a, b) => b.confidence.compareTo(a.confidence));

  final kept = <YoloBox>[];
  for (final candidate in candidates) {
    var overlaps = false;
    for (final existing in kept) {
      if (boxIou(candidate, existing) >= iouThreshold) {
        overlaps = true;
        break;
      }
    }
    if (!overlaps) {
      kept.add(candidate);
    }
  }

  return (maxRawConf, kept);
}

class _PreparedDetectorFrame {
  const _PreparedDetectorFrame({
    required this.rgbBytes,
    required this.width,
    required this.height,
    required this.detectorTensor,
    required this.scale,
    required this.padX,
    required this.padY,
  });

  final Uint8List rgbBytes;
  final int width;
  final int height;
  final Float32List detectorTensor;
  final double scale;
  final int padX;
  final int padY;
}

class RoiPreprocessRequest {
  const RoiPreprocessRequest({
    required this.rgbBytes,
    required this.width,
    required this.height,
    required this.boxes,
  });

  final Uint8List rgbBytes;
  final int width;
  final int height;
  final List<List<double>> boxes;
}

/// Converts any decoded [img.Image] (including RGBA PNGs with transparency)
/// into a clean 3-channel RGB image composited over white `(255, 255, 255)`.
img.Image toOpaqueRgbImage(img.Image source) {
  final oriented = img.bakeOrientation(source);
  var working = oriented;
  final longest = math.max(working.width, working.height);
  if (longest > _maxWorkingImageSide) {
    final ratio = _maxWorkingImageSide / longest;
    working = img.copyResize(
      working,
      width: math.max(1, (working.width * ratio).round()),
      height: math.max(1, (working.height * ratio).round()),
      interpolation: img.Interpolation.linear,
    );
  }

  if (working.numChannels == 3 && !working.hasAlpha) {
    return working;
  }

  final rgba = working.getBytes(order: img.ChannelOrder.rgba);
  final pixelCount = working.width * working.height;
  final rgb = Uint8List(pixelCount * 3);
  for (var i = 0; i < pixelCount; i++) {
    final r = rgba[i * 4];
    final g = rgba[i * 4 + 1];
    final b = rgba[i * 4 + 2];
    final a = rgba[i * 4 + 3];
    if (a == 255) {
      rgb[i * 3] = r;
      rgb[i * 3 + 1] = g;
      rgb[i * 3 + 2] = b;
    } else if (a == 0) {
      rgb[i * 3] = 255;
      rgb[i * 3 + 1] = 255;
      rgb[i * 3 + 2] = 255;
    } else {
      final invA = 255 - a;
      rgb[i * 3] = (r * a + 255 * invA + 127) ~/ 255;
      rgb[i * 3 + 1] = (g * a + 255 * invA + 127) ~/ 255;
      rgb[i * 3 + 2] = (b * a + 255 * invA + 127) ~/ 255;
    }
  }
  return img.Image.fromBytes(
    width: working.width,
    height: working.height,
    bytes: rgb.buffer,
    numChannels: 3,
    order: img.ChannelOrder.rgb,
  );
}

/// Aspect-ratio-preserving letterbox into `[targetSize x targetSize]` filled with
/// `padding_rgb = [114, 114, 114]`.
(img.Image, double, int, int) letterboxRgbImage(
  img.Image source,
  int targetSize, {
  int padValue = letterboxPadRgb,
}) {
  final scale = math.min(
    targetSize / source.width,
    targetSize / source.height,
  );
  final newW = math.max(1, (source.width * scale).round());
  final newH = math.max(1, (source.height * scale).round());
  final resized = img.copyResize(
    source,
    width: newW,
    height: newH,
    interpolation: img.Interpolation.linear,
  );

  final canvasBytes = Uint8List(targetSize * targetSize * 3)
    ..fillRange(0, targetSize * targetSize * 3, padValue);
  final resizedBytes = resized.getBytes(order: img.ChannelOrder.rgb);

  final padX = (targetSize - newW) ~/ 2;
  final padY = (targetSize - newH) ~/ 2;
  final rowBytes = newW * 3;
  for (var y = 0; y < newH; y++) {
    final dstOffset = ((padY + y) * targetSize + padX) * 3;
    final srcOffset = y * rowBytes;
    canvasBytes.setRange(dstOffset, dstOffset + rowBytes, resizedBytes, srcOffset);
  }

  final canvas = img.Image.fromBytes(
    width: targetSize,
    height: targetSize,
    bytes: canvasBytes.buffer,
    numChannels: 3,
    order: img.ChannelOrder.rgb,
  );
  return (canvas, scale, padX, padY);
}

/// Applies Pillow-equivalent `ImageEnhance.Contrast(1.2)` followed by
/// `ImageEnhance.Sharpness(1.3)` (`3x3` `SMOOTH` kernel `(1,1,1, 1,5,1, 1,1,1)/13`)
/// on a flat RGB byte buffer of dimensions `[width x height]`.
Uint8List enhanceRoiContrastAndSharpness(
  Uint8List rgb, {
  required int width,
  required int height,
  double contrast = classifierContrastFactor,
  double sharpness = classifierSharpenFactor,
}) {
  final pixelCount = width * height;
  var sumL = 0;
  for (var i = 0; i < pixelCount; i++) {
    final r = rgb[i * 3];
    final g = rgb[i * 3 + 1];
    final b = rgb[i * 3 + 2];
    sumL += (19595 * r + 38470 * g + 7471 * b + 32768) >> 16;
  }
  final meanL = (sumL / pixelCount + 0.5).floor();

  final contrasted = Uint8List(rgb.length);
  for (var i = 0; i < rgb.length; i++) {
    final v = (meanL + contrast * (rgb[i] - meanL)).round();
    contrasted[i] = v < 0 ? 0 : (v > 255 ? 255 : v);
  }

  final sharpened = Uint8List.fromList(contrasted);
  final stride = width * 3;
  for (var y = 1; y < height - 1; y++) {
    final rowPrev = (y - 1) * stride;
    final rowCurr = y * stride;
    final rowNext = (y + 1) * stride;
    for (var x = 1; x < width - 1; x++) {
      final colPrev = (x - 1) * 3;
      final colCurr = x * 3;
      final colNext = (x + 1) * 3;
      for (var c = 0; c < 3; c++) {
        final center = contrasted[rowCurr + colCurr + c];
        final weightedSum =
            contrasted[rowPrev + colPrev + c] +
            contrasted[rowPrev + colCurr + c] +
            contrasted[rowPrev + colNext + c] +
            contrasted[rowCurr + colPrev + c] +
            5 * center +
            contrasted[rowCurr + colNext + c] +
            contrasted[rowNext + colPrev + c] +
            contrasted[rowNext + colCurr + c] +
            contrasted[rowNext + colNext + c];
        final smooth = (weightedSum + 6) ~/ 13;
        final out = (smooth + sharpness * (center - smooth)).round();
        sharpened[rowCurr + colCurr + c] = out < 0 ? 0 : (out > 255 ? 255 : out);
      }
    }
  }
  return sharpened;
}

/// Stage-1 isolate worker: decodes JPEG/PNG once, handles EXIF + alpha, and
/// builds the `[1, 3, 640, 640]` YOLO11l input tensor normalized to `[0.0, 1.0]`.
_PreparedDetectorFrame _prepareDetectorFrame(Uint8List encodedBytes) {
  final decoded = img.decodeImage(encodedBytes);
  if (decoded == null) {
    throw StateError('Cannot decode image');
  }
  final rgbImage = toOpaqueRgbImage(decoded);
  final (letterboxed, scale, padX, padY) = letterboxRgbImage(
    rgbImage,
    detectorInputSize,
  );

  final lbBytes = letterboxed.getBytes(order: img.ChannelOrder.rgb);
  const plane = detectorInputSize * detectorInputSize;
  final tensor = Float32List(3 * plane);
  for (var pixel = 0; pixel < plane; pixel++) {
    final base = pixel * 3;
    tensor[pixel] = lbBytes[base] / 255.0;
    tensor[plane + pixel] = lbBytes[base + 1] / 255.0;
    tensor[2 * plane + pixel] = lbBytes[base + 2] / 255.0;
  }

  return _PreparedDetectorFrame(
    rgbBytes: rgbImage.getBytes(order: img.ChannelOrder.rgb),
    width: rgbImage.width,
    height: rgbImage.height,
    detectorTensor: tensor,
    scale: scale,
    padX: padX,
    padY: padY,
  );
}

/// Stage-2 isolate worker: expands each detected bounding box by 3%, crops ROI,
/// letterboxes to `224x224` with RGB `114`, applies Contrast `1.2` + Sharpen `1.3`,
/// and normalizes with ImageNet mean/std into `[1, 3, 224, 224]` NCHW tensors.
List<Float32List> preprocessClassifierRois(RoiPreprocessRequest request) {
  final fullImage = img.Image.fromBytes(
    width: request.width,
    height: request.height,
    bytes: request.rgbBytes.buffer,
    numChannels: 3,
    order: img.ChannelOrder.rgb,
  );

  const plane = classifierInputSize * classifierInputSize;
  final tensors = <Float32List>[];

  for (final box in request.boxes) {
    final x1 = box[0];
    final y1 = box[1];
    final x2 = box[2];
    final y2 = box[3];
    final bw = x2 - x1;
    final bh = y2 - y1;
    final mx = bw * roiMarginFraction;
    final my = bh * roiMarginFraction;

    final cropX1 = (x1 - mx).floor().clamp(0, request.width - 1);
    final cropY1 = (y1 - my).floor().clamp(0, request.height - 1);
    final cropX2 = (x2 + mx).ceil().clamp(cropX1 + 1, request.width);
    final cropY2 = (y2 + my).ceil().clamp(cropY1 + 1, request.height);

    final roi = img.copyCrop(
      fullImage,
      x: cropX1,
      y: cropY1,
      width: cropX2 - cropX1,
      height: cropY2 - cropY1,
    );

    final (letterboxed, _, _, _) = letterboxRgbImage(roi, classifierInputSize);
    final enhancedBytes = enhanceRoiContrastAndSharpness(
      letterboxed.getBytes(order: img.ChannelOrder.rgb),
      width: classifierInputSize,
      height: classifierInputSize,
    );

    final tensor = Float32List(3 * plane);
    for (var pixel = 0; pixel < plane; pixel++) {
      final rgbBase = pixel * 3;
      for (var c = 0; c < 3; c++) {
        tensor[c * plane + pixel] =
            (enhancedBytes[rgbBase + c] / 255.0 - _mean[c]) / _std[c];
      }
    }
    tensors.add(tensor);
  }

  return tensors;
}

/// Two-stage on-device produce freshness pipeline:
/// 1. `YOLO11l` (`assets/models/detector/yolo11l_final.onnx`) detects and localizes
///    10 produce types (`apple`, `banana`, `bellpepper`, `carrot`, `cucumber`,
///    `mango`, `orange`, `potato`, `strawberry`, `tomato`).
/// 2. The detected produce class routes each ROI to its dedicated `MobileNetV3-Large`
///    classifier (`assets/models/classifiers/mobilenet_v3_large/<produce>/<produce>_mobilenet_v3_large.onnx`),
///    lazy-loaded and bounded in an LRU cache so mobile RAM stays low.
class FreshnessModel {
  FreshnessModel._(this._detectorSession);

  static const _maxCachedClassifiers = 3;
  static FreshnessModel? _instance;
  static Future<FreshnessModel>? _loading;

  final OrtSession _detectorSession;
  final LinkedHashMap<String, OrtSession> _classifierCache =
      LinkedHashMap<String, OrtSession>();
  Future<void> _serialLock = Future<void>.value();

  static Future<FreshnessModel> load() {
    if (_instance != null) return Future<FreshnessModel>.value(_instance!);
    return _loading ??= _create().whenComplete(() {
      _loading = null;
    });
  }

  static Future<FreshnessModel> _create() async {
    final detector = await _openModelSession(detectorAssetPath);
    final model = FreshnessModel._(detector);
    _instance = model;
    return model;
  }

  /// Loads an ONNX model from bundled Flutter assets when present, falling back
  /// to downloading & caching the exact `.onnx` binary from GitHub Releases
  /// when running from a fresh git checkout before `./tool/fetch_models.sh`.
  static Future<OrtSession> _openModelSession(String assetKey) async {
    final ort = OnnxRuntime();
    final options = OrtSessionOptions();
    try {
      return await ort.createSessionFromAsset(assetKey, options: options);
    } catch (_) {
      if (kIsWeb) rethrow;
      final fileName = assetKey.split('/').last;
      final cacheDir = Directory(
        '${Directory.systemTemp.path}${Platform.pathSeparator}vngrocery_onnx_$modelsReleaseTag',
      );
      if (!await cacheDir.exists()) {
        await cacheDir.create(recursive: true);
      }
      final cachedFile = File(
        '${cacheDir.path}${Platform.pathSeparator}$fileName',
      );
      if (!await cachedFile.exists() || await cachedFile.length() == 0) {
        final uri = Uri.parse('$modelsReleaseBaseUrl/$fileName');
        final response = await http.get(uri);
        if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
          throw StateError(
            'Failed to fetch ONNX model $fileName from release ($uri): HTTP ${response.statusCode}',
          );
        }
        final partFile = File('${cachedFile.path}.part');
        await partFile.writeAsBytes(response.bodyBytes, flush: true);
        await partFile.rename(cachedFile.path);
      }
      return ort.createSession(cachedFile.path, options: options);
    }
  }

  Future<T> _synchronized<T>(Future<T> Function() action) {
    final previous = _serialLock;
    final completer = Future<T>(() async {
      await previous.catchError((_) {});
      return action();
    });
    _serialLock = completer.then<void>((_) {}, onError: (_) {});
    return completer;
  }

  Future<OrtSession> _classifierFor(String produce) async {
    final key = produce.trim().toLowerCase();
    final existing = _classifierCache.remove(key);
    if (existing != null) {
      // Re-insert at the end to mark as most-recently used.
      _classifierCache[key] = existing;
      return existing;
    }

    while (_classifierCache.length >= _maxCachedClassifiers) {
      final oldestKey = _classifierCache.keys.first;
      final evicted = _classifierCache.remove(oldestKey);
      if (evicted != null) {
        try {
          await evicted.close();
        } catch (_) {}
      }
    }

    final session = await _openModelSession(classifierAssetPath(key));
    _classifierCache[key] = session;
    return session;
  }

  Future<FreshnessResult> score(Uint8List bytes) {
    return _synchronized(() => _scoreInternal(bytes));
  }

  Future<FreshnessResult> _scoreInternal(Uint8List bytes) async {
    final started = DateTime.now();
    final frame = await compute(_prepareDetectorFrame, bytes);

    final detectorInputName = _detectorSession.inputNames.isNotEmpty
        ? _detectorSession.inputNames.first
        : 'images';
    final detectorInput = await OrtValue.fromList(frame.detectorTensor, [
      1,
      3,
      detectorInputSize,
      detectorInputSize,
    ]);

    List<double> rawDetectorOutput;
    try {
      final outputs = await _detectorSession.run({
        detectorInputName: detectorInput,
      });
      final outputName = _detectorSession.outputNames.isNotEmpty
          ? _detectorSession.outputNames.first
          : 'output0';
      final output = outputs[outputName];
      if (output == null) {
        throw StateError('YOLO11l ONNX detector output is missing');
      }
      try {
        rawDetectorOutput = (await output.asFlattenedList())
            .map((item) => (item as num).toDouble())
            .toList(growable: false);
      } finally {
        await output.dispose();
      }
    } finally {
      await detectorInput.dispose();
    }

    final (maxRawConf, allDetections) = parseYoloDetections(
      rawOutput: rawDetectorOutput,
      imageWidth: frame.width,
      imageHeight: frame.height,
      scale: frame.scale,
      padX: frame.padX,
      padY: frame.padY,
    );

    if (allDetections.isEmpty) {
      return FreshnessResult.fromPipeline(
        detections: const [],
        maxRawDetectionConfidence: maxRawConf,
        elapsed: DateTime.now().difference(started),
        sawProduceTooFar: false,
      );
    }

    final usableBoxes = allDetections
        .where((box) => box.meetsFramingMinimum)
        .take(maxDetectionsToClassify)
        .toList(growable: false);

    if (usableBoxes.isEmpty) {
      return FreshnessResult.fromPipeline(
        detections: const [],
        maxRawDetectionConfidence: maxRawConf,
        elapsed: DateTime.now().difference(started),
        fallbackProduce: allDetections.first.produce,
        sawProduceTooFar: true,
      );
    }

    final roiTensors = await compute(
      preprocessClassifierRois,
      RoiPreprocessRequest(
        rgbBytes: frame.rgbBytes,
        width: frame.width,
        height: frame.height,
        boxes: [
          for (final box in usableBoxes) [box.x1, box.y1, box.x2, box.y2],
        ],
      ),
    );

    final scoredDetections = <ProduceDetection>[];
    for (var i = 0; i < usableBoxes.length; i++) {
      final box = usableBoxes[i];
      final classifier = await _classifierFor(box.produce);
      final inputName = classifier.inputNames.isNotEmpty
          ? classifier.inputNames.first
          : 'images';
      final roiValue = await OrtValue.fromList(roiTensors[i], [
        1,
        3,
        classifierInputSize,
        classifierInputSize,
      ]);

      List<double> logits;
      try {
        final outputs = await classifier.run({inputName: roiValue});
        final outputName = classifier.outputNames.isNotEmpty
            ? classifier.outputNames.first
            : 'logits';
        final output = outputs[outputName];
        if (output == null) {
          throw StateError(
            'MobileNetV3-Large ONNX output is missing for ${box.produce}',
          );
        }
        try {
          logits = (await output.asFlattenedList())
              .map((item) => (item as num).toDouble())
              .toList(growable: false);
        } finally {
          await output.dispose();
        }
      } finally {
        await roiValue.dispose();
      }

      final (freshProb, rottenProb) = classifyFreshRottenLogits(logits);
      scoredDetections.add(
        ProduceDetection(
          produce: box.produce,
          detectionConfidence: box.confidence,
          boundingBox: [box.x1, box.y1, box.x2, box.y2],
          areaFraction: box.areaFraction,
          freshProbability: freshProb,
          rottenProbability: rottenProb,
        ),
      );
    }

    return FreshnessResult.fromPipeline(
      detections: scoredDetections,
      maxRawDetectionConfidence: maxRawConf,
      elapsed: DateTime.now().difference(started),
      sawProduceTooFar: false,
    );
  }
}
