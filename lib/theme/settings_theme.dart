import 'package:flutter/material.dart';

import '../l10n.dart';

class SettingsTheme {
  SettingsTheme._();

  static const Color cobalt = Color(0xFF0078D4);
  static const Color teal = Color(0xFF008299);
  static const Color skyBlue = Color(0xFF2D89EF);
  static const Color indigo = Color(0xFF4617B4);
  static const Color purple = Color(0xFF690092);
  static const Color magenta = Color(0xFFAD0042);
  static const Color orange = Color(0xFFD24726);
  static const Color green = Color(0xFF008A00);

  static const List<AccentPreset> accents = <AccentPreset>[
    AccentPreset('cobalt', 'Cobalt', 'Кобальт', '钴蓝', cobalt),
    AccentPreset('teal', 'Teal', 'Бирюзовый', '青绿', teal),
    AccentPreset('sky', 'Sky Blue', 'Небесный', '天蓝', skyBlue),
    AccentPreset('indigo', 'Indigo', 'Индиго', '靛蓝', indigo),
    AccentPreset('purple', 'Purple', 'Фиолетовый', '紫色', purple),
    AccentPreset('magenta', 'Magenta', 'Пурпурный', '品红', magenta),
    AccentPreset('orange', 'Orange', 'Оранжевый', '橙色', orange),
    AccentPreset('green', 'Green', 'Зелёный', '绿色', green),
  ];

  static Color accentById(String id) {
    for (final AccentPreset preset in accents) {
      if (preset.id == id) return preset.color;
    }
    return cobalt;
  }
}

class AccentPreset {
  const AccentPreset(this.id, this.en, this.ru, this.zh, this.color);

  final String id;
  final String en;
  final String ru;
  final String zh;
  final Color color;

  String label(AppLocale locale) {
    switch (locale) {
      case AppLocale.ru:
        return ru;
      case AppLocale.en:
        return en;
      case AppLocale.zh:
        return zh;
    }
  }
}
