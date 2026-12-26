import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../core/app_theme.dart';

class HomeScreen extends StatefulWidget {
  final void Function(Locale locale) onLocaleChanged;

  const HomeScreen({super.key, required this.onLocaleChanged});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<_PrayerItem> _prayers = [
    _PrayerItem('fajr', '5:00', '5:20'),
    _PrayerItem('dhuhr', '12:30', '12:50'),
    _PrayerItem('asr', '3:45', '4:05'),
    _PrayerItem('maghrib', '6:15', '6:35'),
    _PrayerItem('isha', '7:45', '8:05'),
  ];

  Locale get _locale => Localizations.localeOf(context);

  String _t(String key) => AppStrings.get(_locale, key);

  int get _doneCount => _prayers.where((p) => p.done).length;

  void _toggleLanguage() {
    final next = AppStrings.isArabic(_locale)
        ? const Locale('en')
        : const Locale('ar');
    widget.onLocaleChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_t('app_name')),
        actions: [
          IconButton(
            icon: const Icon(Icons.language),
            tooltip: _t('language'),
            onPressed: _toggleLanguage,
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add),
        label: Text(_t('add_task')),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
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

  Widget _buildBody() {
    if (_currentIndex != 0) {
      return Center(
        child: Text(
          _t('app_name'),
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 100, top: 8),
      children: [
        _buildHeader(),
        for (final p in _prayers) _buildPrayerCard(p),
      ],
    );
  }

  Widget _buildHeader() {
    final progress = _prayers.isEmpty ? 0.0 : _doneCount / _prayers.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppColors.purple,
                  child: Icon(Icons.mosque, color: AppColors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _t('prayers'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  '$_doneCount / ${_prayers.length}',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: AppColors.border,
                color: AppColors.green,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrayerCard(_PrayerItem p) {
    return Card(
      child: CheckboxListTile(
        value: p.done,
        onChanged: (v) => setState(() => p.done = v ?? false),
        title: Text(
          _t(p.key),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${p.start} ← ${p.end}',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        secondary: const Icon(Icons.alarm, color: AppColors.green),
        controlAffinity: ListTileControlAffinity.leading,
      ),
    );
  }
}

class _PrayerItem {
  final String key;
  final String start;
  final String end;
  bool done = false;

  _PrayerItem(this.key, this.start, this.end);
}
