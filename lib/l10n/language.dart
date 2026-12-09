/// App ki bhasha — setting me badli ja sakti hai, phone me save hoti hai.
/// Ye file sirf text (maps) rakhti hai taaki tool/check.dart bina Flutter
/// ke bhi chal jaye. Notifier wala hissa `lang_notifier.dart` me hai.
enum AppLanguage { hinglish, hindi, english, bengali }

extension AppLanguageX on AppLanguage {
  String get code {
    switch (this) {
      case AppLanguage.hinglish:
        return 'hinglish';
      case AppLanguage.hindi:
        return 'hindi';
      case AppLanguage.english:
        return 'en';
      case AppLanguage.bengali:
        return 'bn';
    }
  }

  String get label {
    switch (this) {
      case AppLanguage.hinglish:
        return 'Hinglish 🔤';
      case AppLanguage.hindi:
        return 'हिंदी (देवनागरी)';
      case AppLanguage.english:
        return 'English';
      case AppLanguage.bengali:
        return 'বাংলা (Bengali)';
    }
  }

  static AppLanguage fromCode(String? code) {
    switch (code) {
      case 'hindi':
        return AppLanguage.hindi;
      case 'en':
        return AppLanguage.english;
      case 'bn':
        return AppLanguage.bengali;
      default:
        return AppLanguage.hinglish;
    }
  }
}
