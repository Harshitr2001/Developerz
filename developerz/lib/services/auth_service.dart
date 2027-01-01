import 'dart:typed_data';

import 'package:developerz/models/developer.dart';
import 'package:developerz/services/api_client.dart';

typedef Session = ({String token, Developer user});

class AuthService {
  final ApiClient _api;

  const AuthService(this._api);

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    Uint8List? image,
  }) => _api.sendForm('POST', '/auth/signup', {
    'name': name,
    'email': email,
    'password': password,
  }, image: image);

  Future<Session> logIn(String email, String password) async =>
      _toSession(await _api.post('/auth/login', {'email': email, 'password': password}));

  Future<Session> verifyEmail(String email, String code) async =>
      _toSession(await _api.post('/auth/verify-email', {'email': email, 'code': code}));

  Future<void> resendCode(String email) => _api.post('/auth/resend-code', {'email': email});

  Future<void> forgotPassword(String email) => _api.post('/auth/forgot-password', {'email': email});

  Future<void> resetPassword({
    required String email,
    required String code,
    required String password,
  }) => _api.post('/auth/reset-password', {'email': email, 'code': code, 'password': password});

  Session _toSession(dynamic json) => (
    token: json['token'] as String,
    user: Developer.fromJson(json['user'] as Map<String, dynamic>),
  );
}
