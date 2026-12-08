import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:vngrocery/core/services/freshness_model.dart';
import 'package:vngrocery/features/products/widgets/freshness_mode_sheet.dart';

void main() {
  group('Two-stage ONNX assets & metadata contract', () {
    test('detector and all 10 MobileNetV3-Large metadata specs & ONNX paths are valid', () {
      final detectorFile = File(detectorAssetPath);
      if (detectorFile.existsSync()) {
        expect(detectorFile.lengthSync(), greaterThan(50 * 1024 * 1024));
      }

      final detectorMeta = jsonDecode(
        File('assets/models/detector/export_info.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      expect(detectorMeta['input_shape'], [1, 3, detectorInputSize, detectorInputSize]);
      final classNames = detectorMeta['class_names'] as Map<String, dynamic>;
      expect(classNames.length, produceClasses.length);
      for (var i = 0; i < produceClasses.length; i++) {
        expect(classNames['$i'], produceClasses[i]);
      }

      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('- assets/models/detector/'));

      for (final produce in produceClasses) {
        final onnxPath = classifierAssetPath(produce);
        final onnxFile = File(onnxPath);
        if (onnxFile.existsSync()) {
          expect(onnxFile.lengthSync(), greaterThan(10 * 1024 * 1024));
        }

        final jsonPath = onnxPath.replaceFirst(RegExp(r'\.onnx$'), '.json');
        final meta = jsonDecode(File(jsonPath).readAsStringSync()) as Map<String, dynamic>;
        expect(meta['produce'], produce);
        expect(meta['classes'], ['fresh', 'rotten']);
        expect(meta['input_name'], 'images');
        expect(meta['output_name'], 'logits');
        expect(meta['input_shape'], [1, 3, classifierInputSize, classifierInputSize]);
        expect(meta['contrast_enhancement'], classifierContrastFactor);
        expect(meta['sharpen_factor'], classifierSharpenFactor);
        expect(meta['padding_rgb'], [letterboxPadRgb, letterboxPadRgb, letterboxPadRgb]);

        expect(
          pubspec,
          contains('- assets/models/classifiers/mobilenet_v3_large/$produce/'),
        );
      }
    });
  });

  group('Stage-1 YOLO11l decoding & NMS', () {
    test('un-letterboxes coordinates and suppresses overlapping duplicate anchors', () {
      const anchorsCount = 10;
      final raw = List<double>.filled((4 + produceClasses.length) * anchorsCount, 0.0);

      // Image 400x200 letterboxed into 640x640 -> scale=1.6, newW=640, newH=320, padX=0, padY=160
      const imgW = 400;
      const imgH = 200;
      const scale = 1.6;
      const padX = 0;
      const padY = 160;

      // Anchor 0: strong apple at center of image (orig cx=200, cy=100, w=120, h=100)
      raw[0] = 200 * scale + padX; // cx = 320
      raw[anchorsCount + 0] = 100 * scale + padY; // cy = 320
      raw[2 * anchorsCount + 0] = 120 * scale; // w = 192
      raw[3 * anchorsCount + 0] = 100 * scale; // h = 160
      raw[(4 + 0) * anchorsCount + 0] = 0.94; // class 0 = apple

      // Anchor 1: overlapping lower-confidence duplicate of same box (should be suppressed by NMS)
      raw[1] = 202 * scale + padX;
      raw[anchorsCount + 1] = 101 * scale + padY;
      raw[2 * anchorsCount + 1] = 118 * scale;
      raw[3 * anchorsCount + 1] = 98 * scale;
      raw[(4 + 0) * anchorsCount + 1] = 0.81;

      // Anchor 2: below threshold noise (0.04)
      raw[2] = 50;
      raw[anchorsCount + 2] = 200;
      raw[2 * anchorsCount + 2] = 80;
      raw[3 * anchorsCount + 2] = 80;
      raw[(4 + 9) * anchorsCount + 2] = 0.04;

      final (maxConf, boxes) = parseYoloDetections(
        rawOutput: raw,
        imageWidth: imgW,
        imageHeight: imgH,
        scale: scale,
        padX: padX,
        padY: padY,
        numAnchors: anchorsCount,
      );

      expect(maxConf, closeTo(0.94, 1e-6));
      expect(boxes, hasLength(1));
      expect(boxes.first.produce, 'apple');
      expect(boxes.first.x1, closeTo(140.0, 1e-4));
      expect(boxes.first.y1, closeTo(50.0, 1e-4));
      expect(boxes.first.x2, closeTo(260.0, 1e-4));
      expect(boxes.first.y2, closeTo(150.0, 1e-4));
      expect(boxes.first.meetsFramingMinimum, isTrue);
    });

    test('returns empty list and non-food verdict when max confidence is below threshold', () {
      const anchorsCount = 8;
      final raw = List<double>.filled((4 + produceClasses.length) * anchorsCount, 0.02);
      final (maxConf, boxes) = parseYoloDetections(
        rawOutput: raw,
        imageWidth: 640,
        imageHeight: 480,
        scale: 1.0,
        padX: 0,
        padY: 80,
        numAnchors: anchorsCount,
      );
      expect(boxes, isEmpty);

      final result = FreshnessResult.fromPipeline(
        detections: const [],
        maxRawDetectionConfidence: maxConf,
        elapsed: const Duration(milliseconds: 25),
        sawProduceTooFar: false,
      );
      expect(result.isFood, isFalse);
      expect(result.tooFar, isFalse);
      expect(result.freshness, 'NOT_FOOD');
      expect(DeviceFreshnessScore.fromResult(result), isNull);
    });
  });

  group('Stage-2 MobileNetV3-Large ROI preprocessing & scoring', () {
    test('letterboxes with RGB 114 padding and enhances contrast 1.2 + sharpness 1.3', () {
      final source = img.Image(width: 100, height: 50, numChannels: 3);
      for (var y = 0; y < 50; y++) {
        for (var x = 0; x < 100; x++) {
          source.setPixelRgb(x, y, x < 50 ? 60 : 200, 120, 80);
        }
      }

      final (lb, scale, padX, padY) = letterboxRgbImage(source, classifierInputSize);
      expect(lb.width, classifierInputSize);
      expect(lb.height, classifierInputSize);
      expect(scale, closeTo(2.24, 1e-6));
      expect(padX, 0);
      expect(padY, 56);

      // Top letterbox border must be exact RGB(114, 114, 114).
      final topPixel = lb.getPixel(10, 5);
      expect(topPixel.r, letterboxPadRgb);
      expect(topPixel.g, letterboxPadRgb);
      expect(topPixel.b, letterboxPadRgb);

      final enhanced = enhanceRoiContrastAndSharpness(
        lb.getBytes(order: img.ChannelOrder.rgb),
        width: classifierInputSize,
        height: classifierInputSize,
      );
      expect(enhanced.length, classifierInputSize * classifierInputSize * 3);

      final roiTensors = preprocessClassifierRois(
        RoiPreprocessRequest(
          rgbBytes: Uint8List.fromList(source.getBytes(order: img.ChannelOrder.rgb)),
          width: source.width,
          height: source.height,
          boxes: const [
            [10.0, 5.0, 90.0, 45.0],
          ],
        ),
      );
      expect(roiTensors, hasLength(1));
      expect(
        roiTensors.first.length,
        3 * classifierInputSize * classifierInputSize,
      );
    });

    test('multi-object lot verdict picks the worst item and preserves tooFar gate', () {
      final freshlogits = classifyFreshRottenLogits([3.2, -3.2]);
      final rottenLogits = classifyFreshRottenLogits([-2.8, 2.8]);

      final lotResult = FreshnessResult.fromPipeline(
        detections: [
          ProduceDetection(
            produce: 'apple',
            detectionConfidence: 0.95,
            boundingBox: const [40, 40, 260, 260],
            areaFraction: 0.25,
            freshProbability: freshlogits.$1,
            rottenProbability: freshlogits.$2,
          ),
          ProduceDetection(
            produce: 'apple',
            detectionConfidence: 0.91,
            boundingBox: const [280, 50, 480, 250],
            areaFraction: 0.22,
            freshProbability: rottenLogits.$1,
            rottenProbability: rottenLogits.$2,
          ),
        ],
        maxRawDetectionConfidence: 0.95,
        elapsed: const Duration(milliseconds: 90),
        sawProduceTooFar: false,
      );

      expect(lotResult.isFood, isTrue);
      expect(lotResult.tooFar, isFalse);
      expect(lotResult.detectedProduce, 'apple');
      expect(lotResult.freshness, 'SPOILED');
      expect(lotResult.score, lessThan(2.0));
      expect(lotResult.confidence, greaterThan(0.95));

      final deviceVerdict = DeviceFreshnessScore.fromResult(lotResult);
      expect(deviceVerdict, isNotNull);
      expect(deviceVerdict!.category, 'spoiled');

      final tooFarResult = FreshnessResult.fromPipeline(
        detections: const [],
        maxRawDetectionConfidence: 0.82,
        elapsed: const Duration(milliseconds: 45),
        fallbackProduce: 'tomato',
        sawProduceTooFar: true,
      );
      expect(tooFarResult.isFood, isTrue);
      expect(tooFarResult.tooFar, isTrue);
      expect(tooFarResult.detectedProduce, 'tomato');
      expect(DeviceFreshnessScore.fromResult(tooFarResult), isNull);
    });

    test('produceDisplayName localizes all 10 produce classes in VI and EN', () {
      for (final produce in produceClasses) {
        final vi = produceDisplayName(produce, languageCode: 'vi');
        final en = produceDisplayName(produce, languageCode: 'en');
        expect(vi, isNotEmpty);
        expect(en, isNotEmpty);
        expect(vi, isNot(equals(en)));
      }
    });
  });
}
