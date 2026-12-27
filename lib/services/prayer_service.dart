import 'package:adhan/adhan.dart';

class PrayerTimeEntry {
  const PrayerTimeEntry({
    required this.key,
    required this.time,
  });

  final String key;
  final DateTime time;
}

class PrayerService {
  PrayerService._();

  static final PrayerService instance = PrayerService._();

  // Cairo coordinates
  static const double _latitude = 30.0444;
  static const double _longitude = 31.2357;

  List<PrayerTimeEntry> timesFor(DateTime day) {
    final Coordinates coordinates = Coordinates(_latitude, _longitude);
    final CalculationParameters params =
        CalculationMethod.egyptian.getParameters();
    params.madhab = Madhab.shafi;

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
    final String hour = time.hour.toString().padLeft(2, '0');
    final String minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
