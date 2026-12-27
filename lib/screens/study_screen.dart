import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_theme.dart';
import '../data/study_data.dart';

class StudyScreen extends StatefulWidget {
  const StudyScreen({super.key, required this.isArabic});

  final bool isArabic;

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  static const String _prefsKey = 'study_done_days';

  final Set<int> _doneDays = {};
  bool _showExams = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> saved = prefs.getStringList(_prefsKey) ?? [];
    if (!mounted) return;
    setState(() {
      _doneDays
        ..clear()
        ..addAll(saved.map(int.parse));
    });
  }

  Future<void> _toggle(int day, bool value) async {
    setState(() {
      if (value) {
        _doneDays.add(day);
      } else {
        _doneDays.remove(day);
      }
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _prefsKey,
      _doneDays.map((d) => d.toString()).toList(),
    );
  }

  String _dateText(DateTime date) {
    return '${date.year}/${date.month}/${date.day}';
  }

  String _timeText(DateTime time) {
    final String hour = time.hour.toString().padLeft(2, '0');
    final String minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Widget _toggleBar() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: SegmentedButton<bool>(
        segments: [
          ButtonSegment(
            value: false,
            label: Text(widget.isArabic ? 'المذاكرة' : 'Study plan'),
          ),
          ButtonSegment(
            value: true,
            label: Text(widget.isArabic ? 'الامتحانات' : 'Exams'),
          ),
        ],
        selected: {_showExams},
        onSelectionChanged: (set) {
          setState(() => _showExams = set.first);
        },
      ),
    );
  }

  Widget _planList() {
    final double progress = _doneDays.length / StudyData.plan.length;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.isArabic ? 'جدول النجاح' : 'Success plan'),
              Text(
                '${_doneDays.length} / ${StudyData.plan.length}',
                style: const TextStyle(color: AppColors.green),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.border,
              color: AppColors.green,
            ),
          ),
        ),
        for (final StudyDay day in StudyData.plan)
          Card(
            child: CheckboxListTile(
              value: _doneDays.contains(day.day),
              onChanged: (value) => _toggle(day.day, value ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                '${widget.isArabic ? 'اليوم' : 'Day'} ${day.day}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(day.title),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            widget.isArabic ? 'نصائح مهمة' : 'Tips',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        for (final String tip in StudyData.tips)
          ListTile(
            dense: true,
            leading: const Icon(Icons.check, color: AppColors.green),
            title: Text(tip),
          ),
      ],
    );
  }

  Widget _examList() {
    final DateTime now = DateTime.now();

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        for (final ExamEntry exam in StudyData.exams)
          Card(
            child: ListTile(
              leading: Icon(
                exam.end.isBefore(now)
                    ? Icons.check_circle
                    : Icons.event,
                color: exam.end.isBefore(now)
                    ? AppColors.green
                    : AppColors.textSecondary,
              ),
              title: Text(
                exam.subject,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${_dateText(exam.date)}  '
                '${_timeText(exam.start)} - ${_timeText(exam.end)}'
                '${exam.note.isEmpty ? '' : '\n${exam.note}'}',
              ),
              isThreeLine: exam.note.isNotEmpty,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _toggleBar(),
        Expanded(child: _showExams ? _examList() : _planList()),
      ],
    );
  }
}
