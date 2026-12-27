import 'package:shared_preferences/shared_preferences.dart';

class TasbihService {
  TasbihService._();

  static final TasbihService instance = TasbihService._();

  static const String _countKey = 'tasbih_count';
  static const String _totalKey = 'tasbih_total';
  static const String _targetKey = 'tasbih_target';

  int count = 0;
  int total = 0;
  int target = 33;

  Future<void> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    count = prefs.getInt(_countKey) ?? 0;
    total = prefs.getInt(_totalKey) ?? 0;
    target = prefs.getInt(_targetKey) ?? 33;
  }

  Future<void> _save() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_countKey, count);
    await prefs.setInt(_totalKey, total);
    await prefs.setInt(_targetKey, target);
  }

  Future<bool> increment() async {
    count += 1;
    total += 1;
    final bool reached = target > 0 && count >= target;
    if (reached) {
      count = 0;
    }
    await _save();
    return reached;
  }

  Future<void> reset() async {
    count = 0;
    await _save();
  }

  Future<void> setTarget(int value) async {
    target = value < 0 ? 0 : value;
    count = 0;
    await _save();
  }
}
