import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

typedef JsonObject = Map<String, Object?>;

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  bool get isRetryable =>
      statusCode == null || statusCode == 401 || statusCode! >= 500;

  @override
  String toString() => message;
}

class ApiClient {
  const ApiClient({this.token});

  final String? token;

  Future<Object?> get(String path) => _request('GET', path);

  Future<Object?> post(String path, JsonObject body) =>
      _request('POST', path, body);

  Future<List<JsonObject>> list(String path) async =>
      (await get(path) as List<Object?>).cast<JsonObject>();

  Future<Object?> _request(
    String method,
    String path, [
    JsonObject? body,
  ]) async {
    const origin = String.fromEnvironment('API_BASE_URL');
    final uri = origin.isEmpty
        ? Uri.base.resolve('/api$path')
        : Uri.parse('${origin.replaceFirst(RegExp(r'/+$'), '')}/api$path');
    final request = http.Request(method, uri);
    request.headers['Accept'] = 'application/json';
    if (token case final value?) {
      request.headers['Authorization'] = 'Bearer $value';
    }
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final client = http.Client();
    try {
      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 8));
      final content = _decode(response.bodyBytes);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final detail = content is JsonObject ? content['detail'] : null;
        throw ApiException(
          _errorMessage(detail),
          statusCode: response.statusCode,
        );
      }
      return content;
    } on TimeoutException {
      throw const ApiException('A API demorou a responder.');
    } on http.ClientException {
      throw const ApiException('A conexão com a API está indisponível.');
    } finally {
      client.close();
    }
  }

  String _errorMessage(Object? detail) {
    if (detail is String) return detail;
    if (detail is JsonObject && detail['mensagem'] is String) {
      final message = detail['mensagem'] as String;
      final remaining = detail['saldo_disponivel'];
      return remaining == null ? message : '$message Disponível: $remaining.';
    }
    if (detail is List && detail.isNotEmpty) {
      final first = detail.first;
      if (first is JsonObject && first['msg'] is String) {
        return (first['msg'] as String).replaceFirst('Value error, ', '');
      }
    }
    return 'A API não aceitou a solicitação.';
  }

  Object? _decode(List<int> bytes) {
    if (bytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(bytes));
    } on FormatException {
      return null;
    }
  }
}
