import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageManager {
  static const _localeKey = 'user_locale';

  static Future<void> setLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, locale.languageCode);
  }

  static Future<Locale?> getLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_localeKey);
    if (code == null) return null;
    return Locale(code);
  }

  static Future<bool> hasLocale() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_localeKey);
  }

  static String get(BuildContext context, String key) {
    final locale = Localizations.localeOf(context).languageCode;
    final translations = {
      'dashboard': {
        'en': 'Dashboard',
        'ta': 'டாஷ்போர்டு',
        'hi': 'डैशबोर्ड',
        'or': 'ଡ୍ୟାସବୋର୍ଡ',
      },
      'sendMoney': {
        'en': 'Send Money',
        'ta': 'பணம் அனுப்பு',
        'hi': 'पैसे भेजें',
        'or': 'ଟଙ୍କା ପଠାନ୍ତୁ',
      },
      'viewTransactions': {
        'en': 'View Transactions',
        'ta': 'பரிவர்த்தனைகளை காண்க',
        'hi': 'लेनदेन देखें',
        'or': 'ଲେନଦେନ ଦେଖନ୍ତୁ',
      },
      'changeLanguage': {
        'en': 'Change Language',
        'ta': 'மொழியை மாற்று',
        'hi': 'भाषा बदलें',
        'or': 'ଭାଷା ବଦଳାନ୍ତୁ',
      },
    };

    return translations[key]?[locale] ?? key;
  }
}
