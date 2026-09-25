import 'package:flutter_test/flutter_test.dart';
import 'package:vngrocery/core/services/food_ai_service.dart';
import 'package:vngrocery/features/products/widgets/freshness_mode_sheet.dart';

FoodAiResult _result(String? freshness, {double confidence = 0.8}) =>
    FoodAiResult(
      category: 'rau',
      categoryConfidence: 0.9,
      freshness: freshness,
      freshnessConfidence: confidence,
    );

void main() {
  test('each model class lands on a different band of the scale', () {
    final fresh = DeviceFreshnessScore.fromResult(_result('FRESH'))!;
    final half = DeviceFreshnessScore.fromResult(_result('HALF-FRESH'))!;
    final spoiled = DeviceFreshnessScore.fromResult(_result('SPOILED'))!;

    expect(fresh.score, greaterThan(half.score));
    expect(half.score, greaterThan(spoiled.score));
    expect(fresh.category, 'fresh');
    expect(spoiled.category, 'spoiled');
  });

  test('the model confidence travels with the score', () {
    final verdict = DeviceFreshnessScore.fromResult(
      _result('FRESH', confidence: 0.42),
    )!;
    expect(verdict.confidence, 0.42);
  });

  test('a class this build does not know produces no score at all', () {
    // Rather than inventing a number for an unrecognised verdict, which would
    // be filed as a measured score the server then re-checks against nothing.
    expect(DeviceFreshnessScore.fromResult(_result('MOULDY')), isNull);
    expect(DeviceFreshnessScore.fromResult(_result(null)), isNull);
  });

  test('a missing confidence reads as zero, not as certainty', () {
    final verdict = DeviceFreshnessScore.fromResult(
      const FoodAiResult(
        category: 'rau',
        categoryConfidence: 0.9,
        freshness: 'FRESH',
      ),
    )!;
    expect(verdict.confidence, 0);
  });
}
