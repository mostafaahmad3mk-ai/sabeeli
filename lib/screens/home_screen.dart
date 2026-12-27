import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../core/app_theme.dart';
import '../services/alarm_service.dart';
import '../services/focus_service.dart';
import '../services/prayer_service.dart';
import '../services/tasbih_service.dart';
import 'adhkar_screen.dart';
import 'notes_screen.dart';
import 'settings_screen.dart';
import 'study_screen.dart';
import 'tasbih_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onLocaleChanged});

  final ValueChanged<Locale> onLocaleChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Locale _locale = const Locale('ar');
  int _tab = 0;

  final Set<String> _donePrayers = {};
  final Set<String> _mutedPrayers = {};

  bool get _isArabic => _locale.languageCode == 'ar';

  String _t(String key) => AppStrings.get(_locale, key);

  @override
  void initState() {
    super.initState();
    _startup();
  }

  Future<void> _startup() async {
    await AlarmService.instance.init();
    await AlarmService.instance.requestPermissions();
    await TasbihService.instance.load();
    await FocusService.instance.load();
    await _scheduleToday();
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _scheduleToday() async {
    final List<PrayerTimeEntry> times =
        PrayerService.instance.timesFor(DateTime.now());

    for (int i = 0; i < times.length; i++) {
      final PrayerTimeEntry entry = times[i];
      if (_mutedPrayers.contains(entry.key)) {
        await AlarmService.instance.cancel(100 + i);
        continue;
      }
      await AlarmService.instance.schedule(
        id: 100 + i,
        title: _t(entry.key),
        body: _isArabic ? 'حان وقت الصلاة' : 'It is prayer time',
        when: entry.time.toLocal(),
      );
    }
  }

  void _toggleLanguage() {
    setState(() {
      _locale = _isArabic ? const Locale('en') : const Locale('ar');
    });
    widget.onLocaleChanged(_locale);
  }

  Widget _prayersTab() {
    final List<PrayerTimeEntry> times =
        PrayerService.instance.timesFor(DateTime.now());
    final double progress = _donePrayers.length / times.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 24),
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
                '${_donePrayers.length} / ${times.length}',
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
        for (final PrayerTimeEntry entry in times) _prayerCard(entry),
      ],
    );
  }

  Widget _prayerCard(PrayerTimeEntry entry) {
    final bool done = _donePrayers.contains(entry.key);
    final bool muted = _mutedPrayers.contains(entry.key);

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 6,
        ),
        leading: Checkbox(
          value: done,
          onChanged: (value) {
            setState(() {
              if (value ?? false) {
                _donePrayers.add(entry.key);
              } else {
                _donePrayers.remove(entry.key);
              }
            });
          },
        ),
        title: Text(
          _t(entry.key),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          PrayerService.instance.format(entry.time),
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        trailing: IconButton(
          icon: Icon(
            muted ? Icons.notifications_off : Icons.notifications_active,
            color: muted ? AppColors.textSecondary : AppColors.green,
          ),
          onPressed: () async {
            setState(() {
              if (muted) {
                _mutedPrayers.remove(entry.key);
              } else {
                _mutedPrayers.add(entry.key);
              }
            });
            await _scheduleToday();
          },
        ),
      ),
    );
  }

  Widget _body() {
    switch (_tab) {
      case 0:
        return _prayersTab();
      case 1:
        return AdhkarScreen(isArabic: _isArabic);
      case 2:
        return TasbihScreen(isArabic: _isArabic);
      case 3:
        return StudyScreen(isArabic: _isArabic);
      case 4:
        return NotesScreen(isArabic: _isArabic);
      default:
        return SettingsScreen(isArabic: _isArabic);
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
            icon: const Icon(Icons.fingerprint),
            label: _t('tasbih'),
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
