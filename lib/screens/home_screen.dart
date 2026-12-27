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
  });

  final String key;
  final String start;
  final String end;
  bool done = false;
  bool alarmOn = true;
}

class TaskItem {
  TaskItem(this.title);

  final String title;
  bool done = false;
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
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          title: Text(_t('add_task')),
          content: TextField(
            controller: controller,
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(_t('cancel')),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(controller.text),
              child: Text(_t('save')),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (result != null && result.trim().isNotEmpty) {
      setState(() => _tasks.add(TaskItem(result.trim())));
    }
  }

  Widget _prayersTab() {
    final double progress = _donePrayers / _prayers.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 96),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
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
        for (final prayer in _prayers) _prayerCard(prayer),
        if (_tasks.isNotEmpty) ...[
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              _t('study'),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          for (final task in _tasks) _taskCard(task),
        ],
      ],
    );
  }

  Widget _prayerCard(PrayerItem prayer) {
    return Card(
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
            color:
                prayer.alarmOn ? AppColors.green : AppColors.textSecondary,
          ),
          onPressed: () {
            setState(() => prayer.alarmOn = !prayer.alarmOn);
          },
        ),
      ),
    );
  }

  Widget _taskCard(TaskItem task) {
    return Card(
      child: CheckboxListTile(
        value: task.done,
        onChanged: (value) {
          setState(() => task.done = value ?? false);
        },
        title: Text(task.title),
        controlAffinity: ListTileControlAffinity.leading,
      ),
    );
  }

  Widget _placeholderTab(String key) {
    return Center(
      child: Text(
        _t(key),
        style: const TextStyle(
          fontSize: 20,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _body() {
    switch (_tab) {
      case 0:
        return _prayersTab();
      case 1:
        return _placeholderTab('adhkar');
      case 2:
        return _placeholderTab('study');
      case 3:
        return _placeholderTab('notes');
      default:
        return _placeholderTab('settings');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_t('app_name')),
        actions: [
          IconButton(
            tooltip: _t('language'),
            icon: const Icon(Icons.translate),
            onPressed: _toggleLanguage,
          ),
        ],
      ),
      body: SafeArea(child: _body()),
      floatingActionButton: _tab == 0
          ? FloatingActionButton.extended(
              onPressed: _addTask,
              icon: const Icon(Icons.add),
              label: Text(_t('add_task')),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (index) => setState(() => _tab = index),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.mosque),
            label: _t('prayers'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.menu_book),
            label: _t('adhkar'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.school),
            label: _t('study'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.edit_note),
            label: _t('notes'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: _t('settings'),
          ),
        ],
      ),
    );
  }
}
