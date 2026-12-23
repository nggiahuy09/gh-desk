import '../../../../../base/gateway/database/gd_database.dart';
import '../../domain/entities/water_intake_entity.dart';
import '../../domain/entities/water_preferences_entity.dart';
import '../datasources/local/models/water_preferences_model.dart';

extension WaterLogRowMapper on WaterLogRow {
  WaterLogEntity toDomain() => WaterLogEntity(at: at, id: id, ml: ml);
}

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
