import 'package:flutter/material.dart';

import '../services/game_telemetry.dart';
import 'package:tessera_ui/tessera_ui.dart';

sealed class SettingItem {
  const SettingItem({required this.id});

  final String id;

  bool get focusable => true;
}

class SettingSectionHeader extends SettingItem {
  const SettingSectionHeader(
    String id,
    this.title, {
    this.first = false,
  }) : super(id: id);

  final String title;
  final bool first;

  @override
  bool get focusable => false;
}

class SettingSpacerItem extends SettingItem {
  const SettingSpacerItem(String id, {this.height = 18}) : super(id: id);

  final double height;

  @override
  bool get focusable => false;
}

class SettingGameTelemetryItem extends SettingItem {
  const SettingGameTelemetryItem({
    required super.id,
    required this.telemetry,
    required this.dynamicRange,
    required this.inputOptimization,
    required this.allmEnabled,
  });

  final GameTelemetry telemetry;
  final String dynamicRange;
  final String inputOptimization;
  final bool allmEnabled;

  @override
  bool get focusable => false;
}

class SettingToggleItem extends SettingItem {
  const SettingToggleItem({
    required super.id,
    required this.title,
    required this.value,
    required this.onChanged,
    this.icon,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final TesseraIconId? icon;
  final bool value;
  final ValueChanged<bool> onChanged;
}

class SettingSliderItem extends SettingItem {
  const SettingSliderItem({
    required super.id,
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.icon,
    this.step = 1,
    this.fastStep = 5,
    this.subtitle,
    this.valueFormatter,
  });

  final String title;
  final String? subtitle;
  final TesseraIconId? icon;
  final int value;
  final int min;
  final int max;
  final int step;
  final int fastStep;
  final ValueChanged<int> onChanged;
  final String Function(int value)? valueFormatter;

  String get formattedValue =>
      valueFormatter != null ? valueFormatter!(value) : '$value';
}

class SelectorOption {
  const SelectorOption(this.value, this.label, {this.swatch});

  final String value;
  final String label;
  final Color? swatch;
}

class SettingSelectorItem extends SettingItem {
  const SettingSelectorItem({
    required super.id,
    required this.title,
    required this.value,
    required this.options,
    required this.onChanged,
    this.icon,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final TesseraIconId? icon;
  final String value;
  final List<SelectorOption> options;
  final ValueChanged<String> onChanged;

  SelectorOption? get currentOption {
    for (final SelectorOption o in options) {
      if (o.value == value) return o;
    }
    return null;
  }

  String get currentLabel => currentOption?.label ?? value;

  int get currentIndex {
    for (int i = 0; i < options.length; i++) {
      if (options[i].value == value) return i;
    }
    return 0;
  }
}

class SettingActionItem extends SettingItem {
  const SettingActionItem({
    required super.id,
    required this.title,
    required this.onPressed,
    this.icon,
    this.trailingLabel,
    this.subtitle,
    this.confirmPrompt,
    this.destructive = false,
  });

  final String title;
  final String? subtitle;
  final TesseraIconId? icon;
  final String? trailingLabel;
  final VoidCallback onPressed;
  final String? confirmPrompt;
  final bool destructive;
}

class InfoRowData {
  const InfoRowData(this.label, this.value);

  final String label;
  final String value;
}

class SettingInfoCardItem extends SettingItem {
  const SettingInfoCardItem({
    required super.id,
    required this.rows,
  });

  final List<InfoRowData> rows;

  @override
  bool get focusable => false;
}
