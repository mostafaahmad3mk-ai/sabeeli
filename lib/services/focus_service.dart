import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class FocusService {
  FocusService._();

  static final FocusService instance = FocusService._();

  static const String _endKey = 'focus_end_ms';
  static const String _passKey = 'focus_pass_hash';

  DateTime? endsAt;

  bool get isActive {
    final DateTime? end = endsAt;
    return end != null && end.isAfter(DateTime.now());
  }

  Duration get remaining {
    final DateTime? end = endsAt;
    if (end == null) return Duration.zero;
    final Duration left = end.difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }

  String _hash(String value) {
    return sha256.convert(utf8.encode(value)).toString();
  }

  Future<void> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final int? ms = prefs.getInt(_endKey);
    if (ms == null) {
      endsAt = null;
      return;
    }

    final DateTime end = DateTime.fromMillisecondsSinceEpoch(ms);
    if (end.isAfter(DateTime.now())) {
      endsAt = end;
      await WakelockPlus.enable();
    } else {
      endsAt = null;
      await prefs.remove(_endKey);
    }
  }

  Future<bool> hasPassword() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_passKey) != null;
  }

  Future<void> setPassword(String password) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_passKey, _hash(password));
  }

  Future<bool> checkPassword(String password) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? saved = prefs.getString(_passKey);
    return saved != null && saved == _hash(password);
  }

  Future<void> start(Duration duration) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final DateTime end = DateTime.now().add(duration);
    endsAt = end;
    await prefs.setInt(_endKey, end.millisecondsSinceEpoch);
    await WakelockPlus.enable();
  }

  Future<void> stop() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    endsAt = null;
    await prefs.remove(_endKey);
    await WakelockPlus.disable();
  }

  Future<bool> unlockWithPassword(String password) async {
    final bool ok = await checkPassword(password);
    if (ok) {
      await stop();
    }
    return ok;
  }
}
