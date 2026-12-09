import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'language.dart';
import 'strings.dart';

export 'language.dart';

/// Ek chhota sa notifier — language badalte hi poora app dobara banta hai.
class LanguageNotifier extends ChangeNotifier {
  AppLanguage _language = AppLanguage.hinglish;

  AppLanguage get language => _language;
  Map<String, String> get strings => stringsFor(_language);
  String t(String key) => strings[key] ?? kStringsHinglish[key] ?? key;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _language = AppLanguageX.fromCode(prefs.getString('khata_language'));
    } catch (_) {
      _language = AppLanguage.hinglish;
    }
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage lang) async {
    _language = lang;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('khata_language', lang.code);
    } catch (_) {}
  }
}

final LanguageNotifier languageNotifier = LanguageNotifier();
