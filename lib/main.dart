import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import './screens/onboarding_screen.dart';
import './screens/pin_screen.dart';
import './screens/dashboard_screen.dart';
import './screens/send_money_screen.dart';
import './screens/transaction_list_screen.dart';
import './utils/language_manager.dart';

void main() => runApp(RuralSecureApp());

class RuralSecureApp extends StatefulWidget {
  @override
  _RuralSecureAppState createState() => _RuralSecureAppState();
}

class _RuralSecureAppState extends State<RuralSecureApp> {
  Locale _locale = Locale('en');
  bool _showOnboarding = true;

  @override
  void initState() {
    super.initState();
    _loadLocale();
  }

  void _loadLocale() async {
    final stored = await LanguageManager.getLocale();
    final hasLocale = await LanguageManager.hasLocale();
    setState(() {
      _locale = stored ?? Locale('en');
      _showOnboarding = !hasLocale;
    });
  }

  void _changeLocale(Locale newLocale) {
    setState(() {
      _locale = newLocale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: _locale,
      supportedLocales: const [
        Locale('en'),
        Locale('ta'),
        Locale('hi'),
        Locale('or'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => _showOnboarding
            ? OnboardingScreen(onLocaleChanged: _changeLocale)
            : PinScreen(onLocaleChanged: _changeLocale),
        '/dashboard': (context) => DashboardScreen(onLocaleChanged: _changeLocale),
        '/send': (context) => SendMoneyScreen(onLocaleChanged: _changeLocale),
        '/transactions': (context) => TransactionListScreen(),
      },
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Color(0xFFf5f5e9),
        appBarTheme: AppBarTheme(
          backgroundColor: Color(0xFF708238),
          foregroundColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF708238),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Color(0xFFe0e0d1),
          border: OutlineInputBorder(),
        ),
      ),
    );
  }
}
