import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_exceptions.dart';
import 'auth_api.dart';
import 'auth_models.dart';
import 'token_store.dart';

class AuthNotifier extends ChangeNotifier {
  static const accessKey = 'auth_access_token',
      refreshKey = 'auth_refresh_token',
      sessionStartedKey = 'auth_session_started';
  final SharedPreferences prefs;
  final AuthApi api;
  final TokenStore tokens;
  AppUser? _user;
  String? _access;
  bool restoring = true;
  String? error;
  AuthNotifier(this.prefs, this.api, this.tokens);
  AppUser? get user => _user;
  String? get accessToken => _access;
  bool get isAuthenticated => _user != null;
  bool has(Role role) => _user != null && _user!.role.level >= role.level;
  Future<void> restore() async {
    final started = prefs.getInt(sessionStartedKey);
    if (started != null &&
        DateTime.now().difference(
              DateTime.fromMillisecondsSinceEpoch(started),
            ) >
            const Duration(hours: 2)) {
      await logout();
      restoring = false;
      return;
    }
    _access = prefs.getString(accessKey);
    tokens.token = _access;
    tokens.refresh = refreshTokens;
    final refresh = prefs.getString(refreshKey);
    if (_access == null) {
      restoring = false;
      notifyListeners();
      return;
    }
    try {
      _user = await api.me();
    } on UnauthorizedException {
      if (refresh != null) {
        try {
          await _save(await api.refresh(refresh));
        } catch (_) {
          await logout();
        }
      } else {
        await logout();
      }
    } catch (e) {
      error = e.toString();
    }
    restoring = false;
    notifyListeners();
  }

  Future<void> _save(AuthResult r) async {
    _access = r.accessToken;
    tokens.token = r.accessToken;
    _user = r.user;
    await prefs.setString(accessKey, r.accessToken);
    await prefs.setString(refreshKey, r.refreshToken);
    await prefs.setInt(
      sessionStartedKey,
      prefs.getInt(sessionStartedKey) ?? DateTime.now().millisecondsSinceEpoch,
    );
    tokens.refresh = refreshTokens;
  }

  Future<bool> refreshTokens() async {
    final refresh = prefs.getString(refreshKey);
    if (refresh == null) return false;
    try {
      await _save(await api.refresh(refresh));
      notifyListeners();
      return true;
    } catch (_) {
      await logout();
      return false;
    }
  }

  Future<void> login(String u, String p) async {
    error = null;
    await _save(await api.login(u, p));
    notifyListeners();
  }

  Future<void> register(String n, String e, String p) async {
    error = null;
    await _save(await api.register(n, e, p));
    notifyListeners();
  }

  Future<void> logout() async {
    _user = null;
    _access = null;
    tokens.token = null;
    await prefs.remove(accessKey);
    await prefs.remove(refreshKey);
    await prefs.remove(sessionStartedKey);
    tokens.refresh = null;
    notifyListeners();
  }
}
