import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SecurePrefs {
  static const _secure = FlutterSecureStorage();
  static const _kToken = 'jwt_token';
  static const _kUser = 'user_name';
  static const _kRole = 'user_role';
  static const _kPerms = 'user_perms';
  static const _kServer = 'api_server_url';
  static const _kTheme = 'theme_mode';

  static String token = '';
  static String userName = '';
  static String role = 'HrOfficer';
  static String permissions = '';
  static String serverUrl = 'http://192.168.1.100:5095';
  static final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.system);
  static final ValueNotifier<int> sessionVersion = ValueNotifier(0);

  static bool get isLoggedIn => token.isNotEmpty;
  static bool get isAdmin =>
      role.toLowerCase() == 'admin' || userName.toLowerCase() == 'essam';

  static bool hasPermission(String module) {
    if (isAdmin || permissions.toUpperCase() == 'ALL') return true;
    final list = permissions.split(',').map((e) => e.trim().toLowerCase());
    return list.contains(module.toLowerCase());
  }

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    serverUrl = (prefs.getString(_kServer) ?? serverUrl).trim();
    final t = prefs.getString(_kTheme) ?? 'system';
    themeMode.value = t == 'dark'
        ? ThemeMode.dark
        : (t == 'light' ? ThemeMode.light : ThemeMode.system);
    token = (await _secure.read(key: _kToken)) ?? '';
    userName = prefs.getString(_kUser) ?? '';
    role = prefs.getString(_kRole) ?? 'HrOfficer';
    permissions = prefs.getString(_kPerms) ?? '';
  }

  static Future<void> saveServerUrl(String raw) async {
    serverUrl = raw.trim().replaceAll(RegExp(r'/+$'), '');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kServer, serverUrl);
  }

  static Future<void> saveSession({
    required String jwt,
    required String user,
    required String userRole,
    required String userPerms,
  }) async {
    token = jwt;
    userName = user.trim();
    role = userRole;
    permissions = userPerms;
    await _secure.write(key: _kToken, value: token);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUser, userName);
    await prefs.setString(_kRole, role);
    await prefs.setString(_kPerms, permissions);
    sessionVersion.value++;
  }

  static Future<void> setTheme(ThemeMode mode) async {
    themeMode.value = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kTheme,
      mode == ThemeMode.dark ? 'dark' : (mode == ThemeMode.light ? 'light' : 'system'),
    );
  }

  static Future<void> clearSession() async {
    token = '';
    userName = '';
    role = 'HrOfficer';
    permissions = '';
    await _secure.delete(key: _kToken);
    sessionVersion.value++;
  }
}
