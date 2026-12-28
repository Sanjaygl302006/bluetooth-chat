import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists security preferences using platform secure storage, with an
/// in-memory fallback for environments/tests where native plugins are absent.
class SessionStore {
  static const _keyAppLock = 'app_lock_enabled';
  static const _keyHostApproval = 'host_approval_required';
  static const _keyLastSessionId = 'last_session_id';

  final FlutterSecureStorage _storage;
  final Map<String, String> _memoryFallback = {};

  SessionStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<void> _write(String key, String value) async {
    _memoryFallback[key] = value;
    try {
      await _storage.write(key: key, value: value);
    } on MissingPluginException {
      // Safe fallback in widget tests or unsupported desktop targets.
    } catch (_) {
      // Ignore storage errors and keep in-memory state.
    }
  }

  Future<String?> _read(String key) async {
    try {
      final val = await _storage.read(key: key);
      if (val != null) return val;
    } on MissingPluginException {
      // Safe fallback.
    } catch (_) {
      // Ignore.
    }
    return _memoryFallback[key];
  }

  Future<void> _delete(String key) async {
    _memoryFallback.remove(key);
    try {
      await _storage.delete(key: key);
    } on MissingPluginException {
      // Safe fallback.
    } catch (_) {
      // Ignore.
    }
  }

  Future<bool> getAppLockEnabled() async {
    final v = await _read(_keyAppLock);
    return v == null ? true : v == 'true';
  }

  Future<void> setAppLockEnabled(bool enabled) async {
    await _write(_keyAppLock, enabled.toString());
  }

  Future<bool> getHostApprovalRequired() async {
    final v = await _read(_keyHostApproval);
    return v == null ? true : v == 'true';
  }

  Future<void> setHostApprovalRequired(bool required) async {
    await _write(_keyHostApproval, required.toString());
  }

  Future<void> saveLastSessionId(String sessionId) async {
    await _write(_keyLastSessionId, sessionId);
  }

  Future<void> clearAll() async {
    await _delete(_keyLastSessionId);
  }
}
