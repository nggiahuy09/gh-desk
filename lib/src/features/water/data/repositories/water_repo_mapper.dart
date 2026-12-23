import '../../domain/entities/water_preferences_entity.dart';
import '../datasources/local/models/water_preferences_model.dart';

extension WaterPreferencesModelMapper on WaterPreferencesModel? {
  WaterPreferencesEntity toDomain() {
    final goalMl = this?.goalMl;
    return WaterPreferencesEntity(
      glassSize: WaterGlassSize.fromStored(this?.glassMl),
      goalMl: goalMl != null && goalMl > 0 ? goalMl : WaterPreferencesEntity.defaultGoalMl,
    );
  }
}

extension WaterPreferencesEntityMapper on WaterPreferencesEntity {
  WaterPreferencesModel toModel() => WaterPreferencesModel(glassMl: glassSize.toStored(), goalMl: goalMl);
}
