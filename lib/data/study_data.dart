class StudyDay {
  const StudyDay({required this.day, required this.title});

  final int day;
  final String title;
}

class ExamEntry {
  const ExamEntry({
    required this.subject,
    required this.date,
    required this.startHour,
    required this.startMinute,
    required this.durationMinutes,
    this.note = '',
  });

  final String subject;
  final DateTime date;
  final int startHour;
  final int startMinute;
  final int durationMinutes;
  final String note;

  DateTime get start =>
      DateTime(date.year, date.month, date.day, startHour, startMinute);

  DateTime get end => start.add(Duration(minutes: durationMinutes));
}

class StudyData {
  StudyData._();

  static const List<StudyDay> plan = [
    StudyDay(day: 1, title: 'Unit (1) Science'),
    StudyDay(day: 2, title: 'Unit (1,2) Math'),
    StudyDay(day: 3, title: 'دراسات الوحدة (1,3)'),
    StudyDay(day: 4, title: 'نحو كله + التعبير + كل نصوص الاستماع'),
    StudyDay(day: 5, title: 'Unit (2) Science'),
    StudyDay(day: 6, title: 'Unit (1,2,3,4) English'),
    StudyDay(day: 7, title: 'Unit (3,4) Math'),
    StudyDay(day: 8, title: 'دراسات الوحدة (2,4)'),
    StudyDay(day: 9, title: 'كل النصوص والقراءة'),
    StudyDay(day: 10, title: 'Unit (3) Science'),
    StudyDay(day: 11, title: 'Unit (5,6,story) English'),
    StudyDay(day: 12, title: 'Unit (4) Science'),
    StudyDay(day: 13, title: 'New close up + Deutsch'),
    StudyDay(day: 14, title: 'دين + ICT'),
  ];

  static const List<String> tips = [
    'حل أسئلة بعد كل درس',
    'مراجعة الكلمات والقواعد في الإنجليزي يوميا',
    'تخصيص وقت لحفظ القوانين والتعريفات',
    'يوم الجمعة لحل امتحان شامل',
    'عدم تأجيل أي درس لليوم التالي',
  ];

  static final List<ExamEntry> exams = [
    ExamEntry(
      subject: 'اللغة الأجنبية الأولى',
      date: DateTime(2027, 1, 3),
      startHour: 9,
      startMinute: 0,
      durationMinutes: 120,
    ),
    ExamEntry(
      subject: 'اللغة الأجنبية الثانية',
      date: DateTime(2027, 1, 4),
      startHour: 9,
      startMinute: 0,
      durationMinutes: 90,
    ),
    ExamEntry(
      subject: 'التربية الدينية',
      date: DateTime(2027, 1, 14),
      startHour: 9,
      startMinute: 0,
      durationMinutes: 90,
    ),
    ExamEntry(
      subject: 'التربية الفنية',
      date: DateTime(2027, 1, 14),
      startHour: 11,
      startMinute: 0,
      durationMinutes: 120,
    ),
    ExamEntry(
      subject: 'اللغة العربية والخط والإملاء',
      date: DateTime(2027, 1, 16),
      startHour: 9,
      startMinute: 0,
      durationMinutes: 150,
      note: 'تخصص العشرون دقيقة الأخيرة للإملاء',
    ),
    ExamEntry(
      subject: 'الدراسات الاجتماعية',
      date: DateTime(2027, 1, 17),
      startHour: 9,
      startMinute: 0,
      durationMinutes: 120,
    ),
    ExamEntry(
      subject: 'اللغة الأجنبية',
      date: DateTime(2027, 1, 18),
      startHour: 9,
      startMinute: 0,
      durationMinutes: 120,
    ),
    ExamEntry(
      subject: 'الرياضيات',
      date: DateTime(2027, 1, 20),
      startHour: 9,
      startMinute: 0,
      durationMinutes: 120,
    ),
    ExamEntry(
      subject: 'الكمبيوتر وتكنولوجيا المعلومات',
      date: DateTime(2027, 1, 20),
      startHour: 11,
      startMinute: 30,
      durationMinutes: 60,
    ),
    ExamEntry(
      subject: 'العلوم',
      date: DateTime(2027, 1, 21),
      startHour: 9,
      startMinute: 0,
      durationMinutes: 120,
    ),
  ];
}
