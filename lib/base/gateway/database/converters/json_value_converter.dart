import 'dart:convert';

import 'package:drift/drift.dart';

// Stores any JSON value (bool, num, String, List, Map) as its JSON text.
final class JsonValueConverter extends TypeConverter<Object, String> {
  const JsonValueConverter();

  @override
  Object fromSql(String fromDb) => jsonDecode(fromDb) as Object;

  @override
  String toSql(Object value) => jsonEncode(value);
}
