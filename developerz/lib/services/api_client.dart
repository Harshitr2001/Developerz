import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// A failed request, with a message that can be shown to the user.
class ApiException implements Exception {
  final String message;

  /// Machine-readable reason, such as `EMAIL_NOT_VERIFIED`.
  final String? code;

  const ApiException(this.message, {this.code});

  @override
  String toString() => message;
}

/// The only place that talks to the API: adds the session token, applies a
/// timeout and turns every failure into an [ApiException].
class ApiClient {
  static const _timeout = Duration(seconds: 60);

  final http.Client _http;
  final String baseUrl;

  /// Sent with every request while someone is logged in.
  String? token;

  /// Called when the server no longer accepts [token].
  VoidCallback? onSessionEnded;

  ApiClient(this._http, {required this.baseUrl});

  Future<dynamic> get(String path, [Map<String, String>? query]) =>
      _send(http.Request('GET', _uri(path, query)));

  Future<dynamic> post(String path, Map<String, dynamic> body) => _sendJson('POST', path, body);

  Future<dynamic> put(String path, [Map<String, dynamic> body = const {}]) =>
      _sendJson('PUT', path, body);

  Future<dynamic> delete(String path) => _send(http.Request('DELETE', _uri(path)));

  /// Sends [fields] as a form, with an optional [image]. Lists become JSON text.
  Future<dynamic> sendForm(
    String method,
    String path,
    Map<String, Object> fields, {
    Uint8List? image,
  }) {
    final request = http.MultipartRequest(method, _uri(path));
    fields.forEach((name, value) {
      request.fields[name] = value is String ? value : jsonEncode(value);
    });
    if (image != null) {
      request.files.add(http.MultipartFile.fromBytes('image', image, filename: 'image'));
    }
    return _send(request);
  }

  /// Full address of an uploaded picture. Local uploads are sent as a path.
  String fileUrl(String path) => path.startsWith('/') ? '$baseUrl$path' : path;

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$baseUrl/api$path').replace(queryParameters: query);

  Future<dynamic> _sendJson(String method, String path, Map<String, dynamic> body) {
    final request = http.Request(method, _uri(path))
      ..headers['Content-Type'] = 'application/json'
      ..body = jsonEncode(body);
    return _send(request);
  }

  Future<dynamic> _send(http.BaseRequest request) async {
    final sentToken = token;
    if (sentToken != null) request.headers['Authorization'] = 'Bearer $sentToken';

    final http.Response response;
    try {
      response = await _http.send(request).then(http.Response.fromStream).timeout(_timeout);
    } on Exception {
      throw const ApiException("Can't reach Developerz. Check your connection and try again.");
    }

    final body = _decode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) return body;

    final error = body is Map ? body : const {};
    final code = error['code'] as String?;
    if (code == 'NOT_LOGGED_IN' && sentToken != null && sentToken == token) {
      onSessionEnded?.call();
    }
    throw ApiException(
      error['message'] as String? ?? 'Something went wrong. Please try again.',
      code: code,
    );
  }

  dynamic _decode(String body) {
    try {
      return jsonDecode(body);
    } on FormatException {
      return null;
    }
  }
}
