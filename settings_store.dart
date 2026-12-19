import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum HistoryLayout { list, grid2x2, grid3x4 }

extension HistoryLayoutX on HistoryLayout {
  String get label => switch (this) {
        HistoryLayout.list => 'فهرست',
        HistoryLayout.grid2x2 => '۲ × ۲',
        HistoryLayout.grid3x4 => '۳ × ۴',
      };

  /// Columns used by the history view.
  int get columns => switch (this) {
        HistoryLayout.list => 1,
        HistoryLayout.grid2x2 => 2,
        HistoryLayout.grid3x4 => 3,
      };
}

class SettingsStore extends ChangeNotifier {
  SettingsStore(this._prefs) {
    fixSpelling = _prefs.getBool('fixSpelling') ?? true;
    punctuation = _prefs.getBool('punctuation') ?? true;
    numbersToDigits = _prefs.getBool('numbersToDigits') ?? true;
    layout = HistoryLayout.values[
        (_prefs.getInt('layout') ?? 0).clamp(0, HistoryLayout.values.length - 1)];
    dictionary = _prefs.getStringList('dictionary') ?? [];
  }

  final SharedPreferences _prefs;

  late bool fixSpelling;
  late bool punctuation;
  late bool numbersToDigits;
  late HistoryLayout layout;
  late List<String> dictionary;

  static Future<SettingsStore> load() async =>
      SettingsStore(await SharedPreferences.getInstance());

  void setFixSpelling(bool v) {
    fixSpelling = v;
    _prefs.setBool('fixSpelling', v);
    notifyListeners();
  }

  void setPunctuation(bool v) {
    punctuation = v;
    _prefs.setBool('punctuation', v);
    notifyListeners();
  }

  void setNumbersToDigits(bool v) {
    numbersToDigits = v;
    _prefs.setBool('numbersToDigits', v);
    notifyListeners();
  }

  void setLayout(HistoryLayout v) {
    layout = v;
    _prefs.setInt('layout', v.index);
    notifyListeners();
  }

  void addWord(String word) {
    final w = word.trim();
    if (w.isEmpty || dictionary.contains(w)) return;
    dictionary = [...dictionary, w];
    _prefs.setStringList('dictionary', dictionary);
    notifyListeners();
  }

  void removeWord(String word) {
    dictionary = dictionary.where((e) => e != word).toList();
    _prefs.setStringList('dictionary', dictionary);
    notifyListeners();
  }
}
