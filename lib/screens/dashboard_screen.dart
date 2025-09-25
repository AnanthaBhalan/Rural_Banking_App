import 'package:flutter/material.dart';
import '../utils/language_manager.dart';

class DashboardScreen extends StatelessWidget {
  final void Function(Locale) onLocaleChanged;

  const DashboardScreen({Key? key, required this.onLocaleChanged}) : super(key: key);

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Choose Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _languageOption(context, 'English', Locale('en')),
            _languageOption(context, 'தமிழ்', Locale('ta')),
            _languageOption(context, 'हिन्दी', Locale('hi')),
            _languageOption(context, 'ଓଡ଼ିଆ', Locale('or')),
          ],
        ),
      ),
    );
  }

  Widget _languageOption(BuildContext context, String label, Locale locale) {
    return ListTile(
      title: Text(label),
      onTap: () {
        Navigator.pop(context);
        LanguageManager.setLocale(locale);
        onLocaleChanged(locale);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('RuralSecure — ${LanguageManager.get(context, 'dashboard')}'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/send'),
              child: Text(LanguageManager.get(context, 'sendMoney')),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/transactions'),
              child: Text(LanguageManager.get(context, 'viewTransactions')),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _showLanguageDialog(context),
              child: Text(LanguageManager.get(context, 'changeLanguage')),
            ),
          ],
        ),
      ),
    );
  }
}
