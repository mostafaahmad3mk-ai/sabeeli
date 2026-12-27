class Dhikr {
  const Dhikr({
    required this.id,
    required this.category,
    required this.textAr,
    required this.count,
    this.source = '',
  });

  final String id;
  final String category;
  final String textAr;
  final int count;
  final String source;
}

class AdhkarCategory {
  const AdhkarCategory({
    required this.id,
    required this.nameAr,
    required this.nameEn,
  });

  final String id;
  final String nameAr;
  final String nameEn;
}

class AdhkarData {
  AdhkarData._();

  static const List<AdhkarCategory> categories = [
    AdhkarCategory(id: 'morning', nameAr: 'أذكار الصباح', nameEn: 'Morning'),
    AdhkarCategory(id: 'evening', nameAr: 'أذكار المساء', nameEn: 'Evening'),
    AdhkarCategory(
      id: 'after_prayer',
      nameAr: 'أذكار بعد الصلاة',
      nameEn: 'After prayer',
    ),
    AdhkarCategory(id: 'sleep', nameAr: 'أذكار النوم', nameEn: 'Sleep'),
    AdhkarCategory(
      id: 'wake',
      nameAr: 'أذكار الاستيقاظ',
      nameEn: 'Waking up',
    ),
  ];

  static const List<Dhikr> all = [
    Dhikr(
      id: 'morning_1',
      category: 'morning',
      textAr: 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، '
          'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ '
          'وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
      count: 1,
      source: 'مسلم',
    ),
    Dhikr(
      id: 'morning_2',
      category: 'morning',
      textAr: 'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، '
          'وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ',
      count: 1,
      source: 'الترمذي',
    ),
    Dhikr(
      id: 'morning_3',
      category: 'morning',
      textAr: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      count: 100,
      source: 'مسلم',
    ),
    Dhikr(
      id: 'morning_4',
      category: 'morning',
      textAr: 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي '
          'الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
      count: 3,
      source: 'أبو داود والترمذي',
    ),
    Dhikr(
      id: 'evening_1',
      category: 'evening',
      textAr: 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، '
          'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ '
          'وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
      count: 1,
      source: 'مسلم',
    ),
    Dhikr(
      id: 'evening_2',
      category: 'evening',
      textAr: 'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، '
          'وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ',
      count: 1,
      source: 'الترمذي',
    ),
    Dhikr(
      id: 'evening_3',
      category: 'evening',
      textAr: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
      count: 3,
      source: 'مسلم',
    ),
    Dhikr(
      id: 'after_1',
      category: 'after_prayer',
      textAr: 'أَسْتَغْفِرُ اللَّهَ',
      count: 3,
      source: 'مسلم',
    ),
    Dhikr(
      id: 'after_2',
      category: 'after_prayer',
      textAr: 'سُبْحَانَ اللَّهِ',
      count: 33,
      source: 'مسلم',
    ),
    Dhikr(
      id: 'after_3',
      category: 'after_prayer',
      textAr: 'الْحَمْدُ لِلَّهِ',
      count: 33,
      source: 'مسلم',
    ),
    Dhikr(
      id: 'after_4',
      category: 'after_prayer',
      textAr: 'اللَّهُ أَكْبَرُ',
      count: 33,
      source: 'مسلم',
    ),
    Dhikr(
      id: 'sleep_1',
      category: 'sleep',
      textAr: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
      count: 1,
      source: 'البخاري',
    ),
    Dhikr(
      id: 'sleep_2',
      category: 'sleep',
      textAr: 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ',
      count: 3,
      source: 'أبو داود',
    ),
    Dhikr(
      id: 'wake_1',
      category: 'wake',
      textAr: 'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا '
          'وَإِلَيْهِ النُّشُورُ',
      count: 1,
      source: 'البخاري',
    ),
  ];

  static List<Dhikr> byCategory(String categoryId) {
    return all.where((dhikr) => dhikr.category == categoryId).toList();
  }
}
