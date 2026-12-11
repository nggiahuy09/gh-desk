// One HTTP endpoint: where it lives, what it asks for, and how its body becomes a model. GET only until an endpoint needs another method.
abstract base class GDApiResource<T> {
  const GDApiResource();

  // Names the call in logs, so it says which endpoint failed; never the query or anything private.
  String get description;

  Map<String, Object?> get queryParameters => const {};

  String get url;

  // Builds the model from the decoded body; throws FormatException (or the model's CheckedFromJsonException) for another shape.
  T parse(Object? data);

  // The decoded body as a JSON object, for a model's fromJson.
  static Map<String, Object?> jsonObjectOf(Object? data) => switch (data) {
    final Map<String, Object?> json => json,
    _ => throw FormatException('Expected a JSON object, got ${data.runtimeType}'),
  };
}
