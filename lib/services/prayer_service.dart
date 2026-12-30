import 'dart:ui' show Locale;

import 'package:adhan/adhan.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_strings.dart';
import 'alarm_service.dart';

class PrayerTimeEntry {
  const PrayerTimeEntry({
    required this.key,
    required this.time,
  });

  final String key;
  final DateTime time;
}

class PrayerMethodOption {
  const PrayerMethodOption({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.method,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final CalculationMethod method;
}

class PrayerService {
  PrayerService._();

  static final PrayerService instance = PrayerService._();

  static const double _latitude = 30.0444;
  static const double _longitude = 31.2357;

  static const List<PrayerMethodOption> methods = [
    PrayerMethodOption(
      id: 'egyptian',
      nameAr: 'الهيئة المصرية',
      nameEn: 'Egyptian',
      method: CalculationMethod.egyptian,
    ),
    PrayerMethodOption(
      id: 'muslim_world_league',
      nameAr: 'رابطة العالم الإسلامي',
      nameEn: 'Muslim World League',
      method: CalculationMethod.muslim_world_league,
    ),
    PrayerMethodOption(
      id: 'umm_al_qura',
      nameAr: 'أم القرى',
      nameEn: 'Umm al-Qura',
      method: CalculationMethod.umm_al_qura,
    ),
    PrayerMethodOption(
      id: 'karachi',
      nameAr: 'كراتشي',
      nameEn: 'Karachi',
      method: CalculationMethod.karachi,
    ),
    PrayerMethodOption(
      id: 'north_america',
      nameAr: 'أمريكا الشمالية',
      nameEn: 'North America',
      method: CalculationMethod.north_america,
    ),
    PrayerMethodOption(
      id: 'dubai',
      nameAr: 'دبي',
      nameEn: 'Dubai',
      method: CalculationMethod.dubai,
    ),
    PrayerMethodOption(
      id: 'kuwait',
      nameAr: 'الكويت',
      nameEn: 'Kuwait',
      method: CalculationMethod.kuwait,
    ),
    PrayerMethodOption(
      id: 'qatar',
      nameAr: 'قطر',
      nameEn: 'Qatar',
      method: CalculationMethod.qatar,
    ),
  ];

  String methodId = 'egyptian';
  bool hanafiAsr = false;
  String languageCode = 'ar';
  final Set<String> mutedPrayers = {};
  final Set<String> donePrayers = {};
  String _doneDate = '';
  Future<void> _queue = Future<void>.value();

  static const int _daysAhead = 7;

  String get _today {
    final DateTime now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  Future<void> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    methodId = prefs.getString('prayer_method') ?? 'egyptian';
    hanafiAsr = prefs.getBool('prayer_hanafi') ?? false;
    languageCode = prefs.getString('locale') ?? 'ar';
    mutedPrayers
      ..clear()
      ..addAll(prefs.getStringList('prayer_muted') ?? const []);
    _doneDate = prefs.getString('prayer_done_date') ?? '';
    donePrayers
      ..clear()
      ..addAll(prefs.getStringList('prayer_done') ?? const []);
    refreshDay();
  }

  /// العلامات بتتصفر مع بداية يوم جديد
  void refreshDay() {
    if (_doneDate == _today) return;
    _doneDate = _today;
    donePrayers.clear();
  }

  Future<void> save() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('prayer_method', methodId);
    await prefs.setBool('prayer_hanafi', hanafiAsr);
    await prefs.setString('locale', languageCode);
    await prefs.setStringList('prayer_muted', mutedPrayers.toList());
    await prefs.setString('prayer_done_date', _doneDate);
    await prefs.setStringList('prayer_done', donePrayers.toList());
  }

  /// طلبات الجدولة بتتنفذ ورا بعض عشان ماتتلخبطش
  Future<void> reschedule() {
    return _queue = _queue.then((_) => _reschedule()).catchError((_) {});
  }

  Future<void> _reschedule() async {
    // 100-104 أرقام النسخة القديمة
    await AlarmService.instance.cancelPending(
      (id) => (id >= 100 && id < 105) || (id >= 1000 && id < 1140),
    );

    final Locale locale = Locale(languageCode);
    final DateTime now = DateTime.now();

    for (int d = 0; d < _daysAhead; d++) {
      final DateTime day = DateTime(now.year, now.month, now.day + d);
      final int dayNumber = DateTime.utc(day.year, day.month, day.day)
              .millisecondsSinceEpoch ~/
          Duration.millisecondsPerDay;
      final List<PrayerTimeEntry> times = timesFor(day);

      for (int i = 0; i < times.length; i++) {
        final PrayerTimeEntry entry = times[i];
        if (mutedPrayers.contains(entry.key)) continue;
        try {
          await AlarmService.instance.schedule(
            id: 1000 + (dayNumber % 14) * 10 + i,
            title: AppStrings.get(locale, entry.key),
            body: languageCode == 'ar' ? 'حان وقت الصلاة' : 'It is prayer time',
            when: entry.time.toLocal(),
          );
        } catch (_) {
          // فشل تنبيه مايوقفش الباقي
        }
      }
    }
  }

  PrayerMethodOption get _current {
    return methods.firstWhere(
      (option) => option.id == methodId,
      orElse: () => methods.first,
    );
  }

  List<PrayerTimeEntry> timesFor(DateTime day) {
    final Coordinates coordinates = Coordinates(_latitude, _longitude);
    final CalculationParameters params = _current.method.getParameters();
    params.madhab = hanafiAsr ? Madhab.hanafi : Madhab.shafi;

    final DateComponents date = DateComponents(day.year, day.month, day.day);
    final PrayerTimes prayers = PrayerTimes(coordinates, date, params);

    return [
      PrayerTimeEntry(key: 'fajr', time: prayers.fajr),
      PrayerTimeEntry(key: 'dhuhr', time: prayers.dhuhr),
      PrayerTimeEntry(key: 'asr', time: prayers.asr),
      PrayerTimeEntry(key: 'maghrib', time: prayers.maghrib),
      PrayerTimeEntry(key: 'isha', time: prayers.isha),
    ];
  }

  String format(DateTime time) {
    final DateTime local = time.toLocal();
    final String hour = local.hour.toString().padLeft(2, '0');
    final String minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
