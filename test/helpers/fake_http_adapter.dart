import 'dart:typed_data';

import 'package:dio/dio.dart';

// Stands in for the network under Dio: answers every request with one canned response, or throws, and keeps the requests it saw.
final class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter.respond(String body, {String contentType = Headers.jsonContentType, int statusCode = 200})
    : _error = null,
      _body = body,
      _contentType = contentType,
      _statusCode = statusCode;

  FakeHttpAdapter.fail(Exception error) : _error = error, _body = '', _contentType = Headers.jsonContentType, _statusCode = 0;

  final Exception? _error;
  final String _body;
  final String _contentType;
  final int _statusCode;

  final _requests = <RequestOptions>[];

  List<RequestOptions> get requests => List.unmodifiable(_requests);

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    _requests.add(options);
    final error = _error;
    if (error != null) throw error;
    return ResponseBody.fromString(
      _body,
      _statusCode,
      headers: {
        Headers.contentTypeHeader: [_contentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
