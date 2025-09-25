import 'package:flutter/material.dart';

class LanguageToggle extends StatelessWidget {
  final Function(Locale) onLocaleChanged;

  LanguageToggle({required this.onLocaleChanged});

  @override
  Widget build(BuildContext context) {
    return DropdownButton<Locale>(
      value: Localizations.localeOf(context),
      onChanged: (Locale? newLocale) {
        if (newLocale != null) onLocaleChanged(newLocale);
      },
      items: [
        Locale('en'),
        Locale('ta'),
        Locale('hi'),
        Locale('or'),
      ].map((locale) {
        return DropdownMenuItem(
          value: locale,
          child: Text(locale.languageCode.toUpperCase()),
        );
      }).toList(),
    );
  }
}
