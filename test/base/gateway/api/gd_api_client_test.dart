import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/base/gateway/api/gd_api_client.dart';
import 'package:gh_deck/base/gateway/api/gd_api_resource.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/log_capture.dart';

const _url = 'https://api.test/v1/items';

final class _ItemsResource extends GDApiResource<Map<String, Object?>> {
  const _ItemsResource();

  @override
  String get description => 'Items list';

  @override
  Map<String, Object?> get queryParameters => const {'secret': 'q-value'};

  @override
  String get url => _url;

  @override
  Map<String, Object?> parse(Object? data) => GDApiResource.jsonObjectOf(data);
}

DioException _dioException(DioExceptionType type) => DioException(
  requestOptions: RequestOptions(path: _url),
  type: type,
);

GDApiClient _clientWith(FakeHttpAdapter adapter) => GDApiClient(Dio()..httpClientAdapter = adapter);

Future<Map<String, Object?>> _get(GDApiClient client) => client.request(const _ItemsResource());

void main() {
  test('a 2xx answer reaches parse as decoded JSON, with the url and query given', () async {
    final adapter = FakeHttpAdapter.respond('{"name": "deck", "count": 2}');

    expect(await _get(_clientWith(adapter)), {'name': 'deck', 'count': 2});
    expect(adapter.requests.single.uri, Uri.parse('$_url?secret=q-value'));
    expect(adapter.requests.single.method, 'GET');
  });

  group('fails as GDNetworkException when the connection', () {
    for (final type in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.connectionError,
      DioExceptionType.badCertificate,
    ]) {
      test('fails with ${type.name}', () async {
        await expectLater(_get(_clientWith(FakeHttpAdapter.fail(_dioException(type)))), throwsA(isA<GDNetworkException>()));
      });
    }

    test('drops with a socket error', () async {
      await expectLater(_get(_clientWith(FakeHttpAdapter.fail(const SocketException('Connection reset')))), throwsA(isA<GDNetworkException>()));
    });
  });

  group('fails as GDServerException when the server', () {
    for (final statusCode in [400, 429, 500, 503]) {
      test('answers $statusCode', () async {
        final adapter = FakeHttpAdapter.respond('{"error": true, "reason": "bad request"}', statusCode: statusCode);

        await expectLater(_get(_clientWith(adapter)), throwsA(isA<GDServerException>()));
      });
    }

    test('sends a JSON body that does not decode', () async {
      await expectLater(_get(_clientWith(FakeHttpAdapter.respond('{"name": '))), throwsA(isA<GDServerException>()));
    });

    test('sends a body the resource rejects', () async {
      final adapter = FakeHttpAdapter.respond('<html>captive portal</html>', contentType: 'text/html');

      await expectLater(_get(_clientWith(adapter)), throwsA(isA<GDServerException>()));
    });
  });

  test('a cancelled request fails as GDUnknownException', () async {
    await expectLater(_get(_clientWith(FakeHttpAdapter.fail(_dioException(DioExceptionType.cancel)))), throwsA(isA<GDUnknownException>()));
  });

  test('logs name the resource and leave the query out, on success and on failure', () async {
    final logs = captureLogs();

    await _get(_clientWith(FakeHttpAdapter.respond('{}')));
    await expectLater(_get(_clientWith(FakeHttpAdapter.respond('{}', statusCode: 500))), throwsA(isA<GDServerException>()));

    final apiLogs = logs.where((record) => record.loggerName == 'Api').map((record) => record.message).toList();
    expect(apiLogs, hasLength(2));
    expect(apiLogs, everyElement(allOf(contains('Items list (GET $_url)'), isNot(contains('q-value')))));
  });

  test('a mapped failure prints neither the query nor the body, so logging it leaks no location', () async {
    final droppedMidResponse = FakeHttpAdapter.fail(HttpException('Connection closed before full header was received', uri: Uri.parse('$_url?secret=q-value')));
    final brokenJson = FakeHttpAdapter.respond('{"secret": "q-value", ');

    for (final adapter in [droppedMidResponse, brokenJson]) {
      await expectLater(_get(_clientWith(adapter)), throwsA(isA<GDException>().having((failure) => failure.toString(), 'toString()', isNot(contains('q-value')))));
    }
  });
}
