import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../core/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onLocaleChanged});

  final ValueChanged<Locale> onLocaleChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class PrayerItem {
  PrayerItem({
    required this.key,
    required this.start,
    required this.end,
    this.done = false,
    this.alarmOn = true,
  });

  final String key;
  final String start;
  final String end;
  bool done;
  bool alarmOn;
}

class TaskItem {
  TaskItem({required this.title, this.done = false});

  final String title;
  bool done;
}

class _HomeScreenState extends State<HomeScreen> {
  Locale _locale = const Locale('ar');
  int _tab = 0;

  final List<PrayerItem> _prayers = [
    PrayerItem(key: 'fajr', start: '05:00', end: '05:20'),
    PrayerItem(key: 'dhuhr', start: '12:30', end: '12:50'),
    PrayerItem(key: 'asr', start: '15:45', end: '16:05'),
    PrayerItem(key: 'maghrib', start: '18:15', end: '18:35'),
    PrayerItem(key: 'isha', start: '19:45', end: '20:05'),
  ];

  final List<TaskItem> _tasks = [];

  String _t(String key) => AppStrings.get(_locale, key);

  int get _donePrayers => _prayers.where((p) => p.done).length;

  void _toggleLanguage() {
    setState(() {
      _locale = _locale.languageCode == 'ar'
          ? const Locale('en')
          : const Locale('ar');
    });
    widget.onLocaleChanged(_locale);
  }

  Future<void> _addTask() async {
    final controller = TextEditingController();

    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          title: Text(_t('add_task')),
          content: TextField(
            controller: controller,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (value) => Navigator.of(context).pop(value),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(_t('cancel')),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(controller.text),
              child: Text(_t('save')),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (result != null && result.trim().isNotEmpty) {
      setState(() => _tasks.add(TaskItem(title: result.trim())));
    }
  }

  Widget _prayersTab() {
    final progress = _donePrayers / _prayers.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 96),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _t('prayers'),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '$_donePrayers / ${_prayers.length}',
                    style: const TextStyle(
                      fontSize: 18,
                      color: AppColors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: AppColors.border,
                  color: AppColors.green,
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
        for (final prayer in _prayers)
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              leading: Checkbox(
                value: prayer.done,
                onChanged: (value) {
                  setState(() => prayer.done = value ?? false);
                },
              ),
              title: Text(
                _t(prayer.key),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                '${prayer.start} - ${prayer.end}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              trailing: IconButton(
                icon: Icon(
                  prayer.alarmOn
                      ? Icons.notifications_active
                      : Icons.notifications_off,
                  color: prayer.alarmOn
                      ? AppColors.green
                      : AppColors.textSecondary,
                ),
                onPressed: () {
                  setState(() => prayer.alarmOn = !prayer.alarmOn);
