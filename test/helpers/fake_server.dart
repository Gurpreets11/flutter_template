import 'dart:convert';
import 'dart:typed_data';

import 'package:core_package/core_package.dart';
import 'package:dio/dio.dart';

/// A scripted backend for tests: no network, just a handler per request.
class FakeServer implements HttpClientAdapter {
  FakeServer(this.handler);

  final ResponseBody Function(RequestOptions options) handler;

  /// Every request the app made, in order.
  final List<RequestOptions> requests = [];

  RequestOptions get lastRequest => requests.last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}

  /// A JSON response with the given status.
  static ResponseBody json(int status, [Object? body]) =>
      ResponseBody.fromString(
        jsonEncode(body ?? <String, dynamic>{}),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  /// A [Dio] wired to [server], with the test base URL.
  static Dio dioFor(FakeServer server) =>
      Dio(BaseOptions(baseUrl: 'https://api.test'))..httpClientAdapter = server;

  /// An [ApiClient] over [dioFor].
  static ApiClient clientFor(FakeServer server) => ApiClient(dioFor(server));
}
