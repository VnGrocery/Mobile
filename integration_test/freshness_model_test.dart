import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:vngrocery/core/services/freshness_model.dart';

/// Runs the on-device model for real, which the unit tests cannot.
///
/// They feed [regionScores] synthetic logits, so they would still pass if the
/// graph were missing, its weights absent or its input renamed - which is the
/// exact failure the router and expert models shipped with for months. This
/// one loads the asset, runs onnxruntime and reads the output back.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the bundled model loads and scores a photo', (tester) async {
    final photo = await rootBundle.load('assets/images/carrots.png');
    final model = await FreshnessModel.load();

    final result = await model.score(photo.buffer.asUint8List());

    // The full frame plus the 3x3 grid, so the batch dimension survived the
    // export: a graph fixed at one image would come back with a single row.
    expect(result.regions, hasLength(10));
    expect(result.regions.first.name, 'full');
    for (final region in result.regions) {
      if (region.score == null) continue;
      expect(region.score, inInclusiveRange(1, 10));
      expect(region.notFood, inInclusiveRange(0, 1));
    }
    expect(result.elapsed, greaterThan(Duration.zero));

    // Printed rather than asserted: what a drawn packshot scores is not a
    // promise, but it is the number to look at when a verdict seems off.
    debugPrint(
      'freshness: ${result.freshness} ${result.score.toStringAsFixed(2)}/10 '
      'food views ${result.foodViews}/10 '
      'notFood ${(result.notFood * 100).toStringAsFixed(1)}% '
      'in ${result.elapsed.inMilliseconds} ms',
    );
  });
}
