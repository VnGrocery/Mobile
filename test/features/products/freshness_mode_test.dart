import 'package:flutter_test/flutter_test.dart';
import 'package:vngrocery/core/services/freshness_model.dart';
import 'package:vngrocery/features/products/widgets/freshness_mode_sheet.dart';

/// Logits for one view, in the order [classes] declares: FRESH, NOT_FOOD,
/// SPOILED. Strong enough that softmax leaves almost all the mass on one class.
const _fresh = [6.0, 0.0, 0.0];
const _spoiled = [0.0, 0.0, 6.0];
const _notFood = [0.0, 6.0, 0.0];
const _half = [3.0, 0.0, 3.0];

/// A verdict over the ten views the model scores: the full frame first, then
/// the 3x3 grid, which is the order [regionNames] uses.
FreshnessResult _result(List<List<double>> views) => FreshnessResult(
  regions: regionScores(views.expand((view) => view).toList()),
  elapsed: Duration.zero,
);

FreshnessResult _every(List<double> view) => _result(List.filled(10, view));

void main() {
  test('the score carries over onto the report scale', () {
    final fresh = DeviceFreshnessScore.fromResult(_every(_fresh))!;
    final half = DeviceFreshnessScore.fromResult(_every(_half))!;
    final spoiled = DeviceFreshnessScore.fromResult(_every(_spoiled))!;

    expect(fresh.score, greaterThan(half.score));
    expect(half.score, greaterThan(spoiled.score));
    expect(fresh.category, 'fresh');
    expect(half.category, 'wilted');
    expect(spoiled.category, 'spoiled');
  });

  test('confidence is high at both ends of the scale, not just the fresh one', () {
    expect(
      DeviceFreshnessScore.fromResult(_every(_fresh))!.confidence,
      greaterThan(0.9),
    );
    expect(
      DeviceFreshnessScore.fromResult(_every(_spoiled))!.confidence,
      greaterThan(0.9),
    );
    // Halfway between the anchors the model is not telling the two apart, and
    // the server weighs the report by this number.
    expect(
      DeviceFreshnessScore.fromResult(_every(_half))!.confidence,
      closeTo(0.5, 0.05),
    );
  });

  test('a photo with no food in it produces no score at all', () {
    // The full frame decides, so a bare table scores nothing even when every
    // tile around it reads as produce.
    final result = _result([_notFood, ...List.filled(9, _fresh)]);

    expect(result.isFood, isFalse);
    expect(DeviceFreshnessScore.fromResult(result), isNull);
  });

  test('produce too small in the frame produces no score at all', () {
    // Two food views out of ten. Below minFoodViews the number would be a
    // guess, and a guess filed as a measurement is worse than no report.
    final result = _result([_fresh, _fresh, ...List.filled(8, _notFood)]);

    expect(result.tooFar, isTrue);
    expect(DeviceFreshnessScore.fromResult(result), isNull);
  });

  test('one bad tile is noise, two is a spoiled patch', () {
    final noise = _result([...List.filled(9, _fresh), _spoiled]);
    final patch = _result([...List.filled(8, _fresh), _spoiled, _spoiled]);

    expect(DeviceFreshnessScore.fromResult(noise)!.category, 'fresh');
    expect(DeviceFreshnessScore.fromResult(patch)!.category, 'spoiled');
  });
}
