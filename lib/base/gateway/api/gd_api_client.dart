import 'dart:io';

import 'package:dio/dio.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:logging/logging.dart';

import '../../domain/exceptions/gd_exception.dart';
import 'gd_api_resource.dart';

// Every HTTP call goes through here; a failed request or an unreadable body leaves as a GDException, never a DioException.
final class GDApiClient {
  GDApiClient(this._dio);

  factory GDApiClient.create() => GDApiClient(Dio(BaseOptions(connectTimeout: _connectTimeout, receiveTimeout: _receiveTimeout)));

  final Dio _dio;

  static const _connectTimeout = Duration(seconds: 10);
  static const _receiveTimeout = Duration(seconds: 15);

  static final _log = Logger('Api');

  // Logs name the resource and its URL, never the query: it can hold the user's location.
  Future<T> request<T>(GDApiResource<T> resource) async {
    final call = '${resource.description} (GET ${resource.url})';
    try {
      final response = await _dio.get<Object?>(resource.url, queryParameters: resource.queryParameters);
      _log.fine('$call: ${response.statusCode}');
      return resource.parse(response.data);
    } on DioException catch (error, stackTrace) {
      _log.fine('$call failed: ${error.type}, status ${error.response?.statusCode}');
      throw _mapDioException(error, stackTrace);
    } on FormatException catch (error, stackTrace) {
      _log.fine('$call returned a body of another shape: ${error.message}');
      throw GDServerException(error, stackTrace);
    } on CheckedFromJsonException catch (error, stackTrace) {
      _log.fine('$call returned a body of another shape: ${error.className}.${error.key}');
      throw GDServerException(error, stackTrace);
    }
  }

  // The failure keeps a summary, not the DioException: its text can hold the URL with the query (an HttpException's uri) or part of the body.
  static GDException _mapDioException(DioException error, StackTrace stackTrace) {
    final summary = 'DioException ${error.type.name}, status ${error.response?.statusCode}, cause ${error.error.runtimeType}';
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError ||
      DioExceptionType.badCertificate => GDNetworkException(summary, stackTrace),
      DioExceptionType.badResponse => GDServerException(summary, stackTrace),
      // Dio reports a socket closed mid-response and a body that is not valid JSON as unknown.
      DioExceptionType.unknown when error.error is IOException => GDNetworkException(summary, stackTrace),
      DioExceptionType.unknown when error.error is FormatException => GDServerException(summary, stackTrace),
      // Nothing here cancels a request or sets a transform timeout.
      DioExceptionType.unknown || DioExceptionType.cancel || DioExceptionType.transformTimeout => GDUnknownException(summary, stackTrace),
    };
  }
}
