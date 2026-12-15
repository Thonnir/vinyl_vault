import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  final SharedPreferences prefs;
  LanguageProvider(this.prefs);

  Locale get locale => Locale(prefs.get('language') == 'en' ? 'en' : 'sk');

  Future<void> change(String code) async {
    if (!await prefs.setString('language', code)) {
      throw StateError('Language not saved');
    }
    notifyListeners();
  }
}
