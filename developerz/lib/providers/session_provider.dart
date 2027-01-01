import 'package:developerz/models/developer.dart';
import 'package:developerz/services/api_client.dart';
import 'package:developerz/services/auth_service.dart';
import 'package:developerz/services/developer_service.dart';
import 'package:developerz/services/token_store.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Who is logged in, if anyone.
class SessionProvider extends ChangeNotifier {
  final ApiClient _api;
  final AuthService _auth;
  final DeveloperService _developers;
  final TokenStore _store;

  Developer? _user;
  bool _isRestoring = true;

  SessionProvider(this._api, this._auth, this._developers, this._store) {
    _api.onSessionEnded = logOut;
  }

  Developer? get user => _user;
  bool get isLoggedIn => _user != null;

  /// True at startup, until the saved session has been checked.
  bool get isRestoring => _isRestoring;

  bool isMe(String? developerId) => developerId != null && developerId == _user?.id;

  Future<void> restore() async {
    try {
      _api.token = await _store.read();
      if (_api.token != null) _user = await _developers.me();
    } on ApiException {
      // An ended session is cleared by onSessionEnded. Without a connection the
      // saved token stays, so the next start can use it.
      if (_user == null) _api.token = null;
    } on PlatformException {
      // The device could not read its secure storage: start logged out.
      _api.token = null;
    } finally {
      _isRestoring = false;
      notifyListeners();
    }
  }

  Future<void> logIn(String email, String password) async =>
      _start(await _auth.logIn(email, password));

  Future<void> verifyEmail(String email, String code) async =>
      _start(await _auth.verifyEmail(email, code));

  Future<void> updateProfile(Map<String, Object> fields, {Uint8List? image}) async {
    _user = await _developers.updateMe(fields, image: image);
    notifyListeners();
  }

  Future<void> logOut() async {
    _api.token = null;
    _user = null;
    notifyListeners();
    await _store.clear();
  }

  Future<void> _start(Session session) async {
    await _store.write(session.token);
    _api.token = session.token;
    _user = session.user;
    notifyListeners();
  }
}
