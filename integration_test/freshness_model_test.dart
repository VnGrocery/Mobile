import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:vngrocery/core/services/freshness_model.dart';

/// Runs the two-stage on-device YOLO11l + MobileNetV3-Large ONNX pipeline for
/// real on bundled device assets.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the two-stage ONNX pipeline detects and scores produce on device', (
    tester,
  ) async {
    final model = await FreshnessModel.load();

    final carrotsPhoto = await rootBundle.load('assets/images/carrots.png');
    final carrotsResult = await model.score(carrotsPhoto.buffer.asUint8List());

    expect(carrotsResult.isFood, isTrue);
    expect(carrotsResult.tooFar, isFalse);
    expect(carrotsResult.detectedProduce, 'carrot');
    expect(carrotsResult.detections, isNotEmpty);
    expect(carrotsResult.score, inInclusiveRange(1.0, 10.0));
    expect(carrotsResult.confidence, inInclusiveRange(0.0, 1.0));
    expect(carrotsResult.elapsed, greaterThan(Duration.zero));

    debugPrint(
      'carrots -> produce=${carrotsResult.detectedProduce} '
      'freshness=${carrotsResult.freshness} '
      'score=${carrotsResult.score.toStringAsFixed(2)}/10 '
      'detections=${carrotsResult.detections.length} '
      'in ${carrotsResult.elapsed.inMilliseconds} ms',
    );

    final nonFoodPhoto = await rootBundle.load('assets/images/app_logo.png');
    final nonFoodResult = await model.score(nonFoodPhoto.buffer.asUint8List());
    expect(nonFoodResult.isFood, isFalse);
    expect(nonFoodResult.freshness, 'NOT_FOOD');
  });
}
