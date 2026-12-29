import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/config/api_config.dart';
import '../models/app_user.dart';

enum ApiErrorKind { network, timeout, invalidCredentials, server }

class ApiException implements Exception {
  const ApiException(this.kind, {this.code, this.serverMessage});

  final ApiErrorKind kind;

  /// The server's machine-readable reason, such as `phone_taken`. The app
  /// maps known codes to localized messages.
  final String? code;

  /// The message the server sent back, when it sent one.
  final String? serverMessage;

  @override
  String toString() => 'ApiException($kind, $code, $serverMessage)';
}

/// Talks to the `/api/user` endpoints of the Raha server (`server/`).
class AuthApi {
  AuthApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  /// Signs in with a phone number in international format (`+963…`) or an
  /// email address.
  Future<AppUser> login({
    required String identifier,
    required String password,
  }) async {
    final data = await _post('/api/user/login', {
      'identifier': identifier,
      'password': password,
    });
    return _userFrom(data, identifier: identifier);
  }

  /// Creates an account. The phone number is required; email is optional.
  Future<AppUser> register({
    required String name,
    required String phone,
    required String password,
    String? email,
  }) async {
    final data = await _post('/api/user/register', {
      'name': name,
      'phone': phone,
      if (email != null && email.isNotEmpty) 'email': email,
      'password': password,
    });
    return _userFrom(data, identifier: phone, name: name, email: email);
  }

  Future<Map<String, Object?>> _post(
    String path,
    Map<String, Object?> body,
  ) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse('$_baseUrl$path'),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(body),
          )
          .timeout(ApiConfig.timeout);
    } on TimeoutException {
      throw const ApiException(ApiErrorKind.timeout);
    } on Exception {
      // SocketException, ClientException, handshake failures, etc.
      throw const ApiException(ApiErrorKind.network);
    }

    // Decode as UTF-8 even when the server omits the charset; otherwise
    // `response.body` falls back to Latin-1 and garbles Arabic messages.
    final data = _decode(utf8.decode(response.bodyBytes, allowMalformed: true));
    if (response.statusCode >= 200 && response.statusCode < 300) return data;

    final code = data['code'];
    throw ApiException(
      response.statusCode == 401
          ? ApiErrorKind.invalidCredentials
          : ApiErrorKind.server,
      code: code is String ? code : null,
      serverMessage: _messageFrom(data),
    );
  }

  /// Error pages and empty bodies are not JSON; treat them as "no data".
  Map<String, Object?> _decode(String body) {
    if (body.isEmpty) return const {};
    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, Object?> ? decoded : const {};
    } on FormatException {
      return const {};
    }
  }

  String? _messageFrom(Map<String, Object?> data) {
    for (final key in const ['msg', 'message', 'error']) {
      final value = data[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    return null;
  }

  AppUser _userFrom(
    Map<String, Object?> data, {
    required String identifier,
    String? name,
    String? email,
  }) {
    final user =
        data['user'] is Map<String, Object?>
            ? data['user']! as Map<String, Object?>
            : data;
    final serverName = user['name'];
    final serverEmail = user['email'];
    final serverPhone = user['phone'];
    final isEmail = identifier.contains('@');
    return AppUser(
      name:
          serverName is String && serverName.isNotEmpty
              ? serverName
              : (name ?? identifier.split('@').first),
      email:
          serverEmail is String && serverEmail.isNotEmpty
              ? serverEmail
              : (email ?? (isEmail ? identifier : '')),
      phone:
          serverPhone is String && serverPhone.isNotEmpty
              ? serverPhone
              : (isEmail ? null : identifier),
    );
  }
}
