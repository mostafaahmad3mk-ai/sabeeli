import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_theme.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SabeeliApp());
}

class SabeeliApp extends StatefulWidget {
  const SabeeliApp({super.key});

  @override
  State<SabeeliApp> createState() => _SabeeliAppState();
}

class _SabeeliAppState extends State<SabeeliApp> {
  Locale _locale = const Locale('ar');

  void _setLocale(Locale locale) {
    setState(() => _locale = locale);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'سبيلي',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      locale: _locale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: HomeScreen(onLocaleChanged: _setLocale),
    );
  }
}
