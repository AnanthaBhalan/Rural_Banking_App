import 'package:flutter/material.dart';
import '../utils/language_manager.dart';
import 'pin_screen.dart';

class OnboardingScreen extends StatelessWidget {
  final void Function(Locale) onLocaleChanged;

  const OnboardingScreen({Key? key, required this.onLocaleChanged}) : super(key: key);

  void _selectLanguage(BuildContext context, Locale locale) async {
    await LanguageManager.setLocale(locale);
    onLocaleChanged(locale);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => PinScreen(onLocaleChanged: onLocaleChanged)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final languages = {
      'English': Locale('en'),
      'தமிழ்': Locale('ta'),
      'हिन्दी': Locale('hi'),
      'ଓଡ଼ିଆ': Locale('or'),
    };

    return Scaffold(
      appBar: AppBar(title: Text('Choose Language')),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: languages.entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ElevatedButton(
              onPressed: () => _selectLanguage(context, entry.value),
              child: Text(entry.key),
            ),
          );
        }).toList(),
      ),
    );
  }
}
