// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'city_search_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CitySearchModel _$CitySearchModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CitySearchModel', json, ($checkedConvert) {
      final val = CitySearchModel(
        $checkedConvert(
          'results',
          (v) =>
              (v as List<dynamic>?)
                  ?.map(
                    (e) => CitySearchResultModel.fromJson(
                      e as Map<String, dynamic>,
                    ),
                  )
                  .toList() ??
              [],
        ),
      );
      return val;
    });

Map<String, dynamic> _$CitySearchModelToJson(CitySearchModel instance) =>
    <String, dynamic>{
      'results': instance.results.map((e) => e.toJson()).toList(),
    };

CitySearchResultModel _$CitySearchResultModelFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CitySearchResultModel', json, ($checkedConvert) {
  final val = CitySearchResultModel(
    name: $checkedConvert('name', (v) => v as String),
    latitude: $checkedConvert('latitude', (v) => (v as num).toDouble()),
    longitude: $checkedConvert('longitude', (v) => (v as num).toDouble()),
    admin1: $checkedConvert('admin1', (v) => v as String?),
    country: $checkedConvert('country', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$CitySearchResultModelToJson(
  CitySearchResultModel instance,
) => <String, dynamic>{
  'admin1': instance.admin1,
  'country': instance.country,
  'name': instance.name,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
};
