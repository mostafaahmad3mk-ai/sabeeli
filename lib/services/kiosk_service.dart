import 'package:flutter/services.dart';

class KioskService {
  KioskService._();

  static final KioskService instance = KioskService._();

  static const MethodChannel _channel = MethodChannel('sabeeli/kiosk');

  Future<bool> lock() async {
    try {
      final bool? ok = await _channel.invokeMethod<bool>('lock');
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> unlock() async {
    try {
      final bool? ok = await _channel.invokeMethod<bool>('unlock');
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }
}
