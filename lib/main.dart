import 'package:flutter/material.dart';

import 'core/app_strings.dart';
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
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      builder: (context, child) {
        return Directionality(
          textDirection: AppStrings.isArabic(_locale)
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: HomeScreen(onLocaleChanged: _setLocale),
    );
  }
}
