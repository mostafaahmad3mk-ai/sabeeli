import 'package:adhan/adhan.dart';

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
