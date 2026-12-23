import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/src/features/water/domain/entities/water_intake_entity.dart';
import 'package:gh_deck/src/features/water/domain/entities/water_preferences_entity.dart';

void main() {
  test("the canvas's 1.25 of 2.0 L is 5 of 8 glasses", () {
    const intake = WaterIntakeEntity(WaterPreferencesEntity(), 1250);

    expect((intake.glasses, intake.glassGoal, intake.progress), (5, 8, 0.625));
  });

  test('a goal that is not a whole number of glasses rounds up, and a part glass is not counted', () {
    const intake = WaterIntakeEntity(WaterPreferencesEntity(glassSize: WaterGlassSize.ml150), 400);

    expect((intake.glasses, intake.glassGoal), (2, 14));
  });

  test('past the goal the glasses go on and the progress stays full', () {
    const intake = WaterIntakeEntity(WaterPreferencesEntity(), 2500);

    expect((intake.glasses, intake.progress), (10, 1.0));
  });
}
