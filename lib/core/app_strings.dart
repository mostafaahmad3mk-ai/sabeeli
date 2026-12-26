import 'package:flutter/material.dart';

class AppStrings {
  AppStrings._();

  static bool isArabic(Locale locale) => locale.languageCode == 'ar';

  static const Map<String, Map<String, String>> _values = {
    'app_name': {'ar': 'سبيلي', 'en': 'Sabeeli'},
    'home': {'ar': 'الرئيسية', 'en': 'Home'},
    'prayers': {'ar': 'الصلوات', 'en': 'Prayers'},
    'adhkar': {'ar': 'الأذكار', 'en': 'Adhkar'},
    'tasbih': {'ar': 'السبحة', 'en': 'Tasbih'},
    'study': {'ar': 'المذاكرة', 'en': 'Study'},
    'exams': {'ar': 'الامتحانات', 'en': 'Exams'},
    'food': {'ar': 'الأكل والشرب', 'en': 'Food and drink'},
    'notes': {'ar': 'الملاحظات', 'en': 'Notes'},
    'cards': {'ar': 'بطاقاتي', 'en': 'My cards'},
    'focus': {'ar': 'وضع التركيز', 'en': 'Focus mode'},
    'alarms': {'ar': 'المنبهات', 'en': 'Alarms'},
    'settings': {'ar': 'الإعدادات', 'en': 'Settings'},
    'permissions': {'ar': 'الأذونات', 'en': 'Permissions'},
    'add_task': {'ar': 'إضافة مهمة', 'en': 'Add task'},
    'save': {'ar': 'حفظ', 'en': 'Save'},
    'cancel': {'ar': 'إلغاء', 'en': 'Cancel'},
    'delete': {'ar': 'حذف', 'en': 'Delete'},
    'language': {'ar': 'اللغة', 'en': 'Language'},
    'fajr': {'ar': 'الفجر', 'en': 'Fajr'},
    'dhuhr': {'ar': 'الظهر', 'en': 'Dhuhr'},
    'asr': {'ar': 'العصر', 'en': 'Asr'},
    'maghrib': {'ar': 'المغرب', 'en': 'Maghrib'},
    'isha': {'ar': 'العشاء', 'en': 'Isha'},
  };

  static String get(Locale locale, String key) {
    final entry = _values[key];
    if (entry == null) return key;
    return entry[locale.languageCode] ?? entry['en'] ?? key;
  }
}
