import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models/setting_item.dart';
import '../services/game_telemetry.dart';
import 'package:tessera_ui/tessera_ui.dart';

class SettingItemRow extends StatelessWidget {
  const SettingItemRow({
    super.key,
    required this.item,
    required this.focused,
    required this.expanded,
    required this.expandedOptionIndex,
    required this.accent,
    required this.s,
    required this.onTap,
    required this.onPickExpandedOption,
  });

  final SettingItem item;
  final bool focused;
  final bool expanded;
  final int expandedOptionIndex;
  final Color accent;
  final S s;
  final VoidCallback onTap;
  final ValueChanged<int> onPickExpandedOption;

  @override
  Widget build(BuildContext context) {
    final SettingItem current = item;
    switch (current) {
      case SettingSectionHeader():
        return TesseraSectionHeader(current.title, first: current.first);
      case SettingSpacerItem():
        return SizedBox(height: current.height);
      case SettingGameTelemetryItem():
        return _buildGameTelemetry(current);
      case SettingToggleItem():
        return _buildToggleRow(current);
      case SettingSliderItem():
        return _buildSliderRow(current);
      case SettingSelectorItem():
        return _buildSelectorRow(current);
      case SettingActionItem():
        return _buildActionRow(current);
      case SettingInfoCardItem():
        return TesseraInfoCard(
          rows: current.rows
              .map((InfoRowData r) => (r.label, r.value))
              .toList(),
        );
    }
  }

  Widget _buildGameTelemetry(SettingGameTelemetryItem item) {
    final GameTelemetry tel = item.telemetry;
    final String res = tel.formattedResolution;
    final String hdr = tel.formattedHdr(item.dynamicRange);
    final String signalLabel = res.isNotEmpty ? '$res $hdr' : hdr;
    final String latencyBase = item.inputOptimization == 'on'
        ? s.tr(ru: 'Ускорение', en: 'Boost', zh: '增强')
        : s.tr(ru: 'Стандарт', en: 'Standard', zh: '标准');
    final String latencyLabel =
        item.allmEnabled ? '$latencyBase · ALLM' : latencyBase;

    return TesseraGameTelemetryCard(
      fpsText: tel.hasFps ? '${tel.frameRate}' : '—',
      vrrLabel: tel.formattedVrr(offLabel: s.off),
      vrrActive: tel.hasVrr,
      signalLabel: signalLabel,
      latencyLabel: latencyLabel,
      fpsTitle: 'FPS',
      vrrTitle: 'VRR',
      signalTitle: s.tr(ru: 'Сигнал', en: 'Signal', zh: '信号'),
      latencyTitle: s.tr(ru: 'Задержка', en: 'Latency', zh: '延迟'),
      audioTitle: s.tr(ru: 'Аудио', en: 'Audio', zh: '音频'),
      audioCodec: tel.formattedAudioCodec,
      accent: accent,
    );
  }

  Widget _buildToggleRow(SettingToggleItem item) {
    return TesseraSettingRow(
      title: item.title,
      subtitle: item.subtitle,
      leadingIcon: item.icon,
      focused: focused,
      trailing: TesseraSwitch(
        value: item.value,
        accent: accent,
        focused: focused,
        statusLabel: item.value ? s.on : s.off,
      ),
      onTap: () {
        onTap();
        item.onChanged(!item.value);
      },
    );
  }

  Widget _buildSliderRow(SettingSliderItem item) {
    final int span = (item.max - item.min).clamp(1, 10000);
    final double ratio = ((item.value - item.min) / span).clamp(0.0, 1.0);

    return TesseraSettingRow(
      title: item.title,
      subtitle: item.subtitle,
      leadingIcon: item.icon,
      focused: focused,
      padding: const EdgeInsets.fromLTRB(18, 13, 18, 14),
      trailing: Text(
        item.formattedValue,
        style: TesseraText.rowValue(focused: focused),
      ),
      belowContent: TesseraSliderTrack(
        ratio: ratio,
        accent: accent,
        focused: focused,
        onRatioChanged: (double t) {
          onTap();
          final int raw = (item.min + t * span).round();
          final int snapped =
              ((raw - item.min) / item.step).round() * item.step + item.min;
          final int clamped = snapped.clamp(item.min, item.max);
          if (clamped != item.value) {
            item.onChanged(clamped);
          }
        },
      ),
      onTap: onTap,
    );
  }

  Widget _buildSelectorRow(SettingSelectorItem item) {
    final Color activeAccent = tesseraResolveAccent(accent);
    return TesseraSettingRow(
      title: item.title,
      subtitle: item.subtitle,
      leadingIcon: item.icon,
      focused: focused,
      trailing: TesseraValueStepper(
        label: item.currentLabel,
        focused: focused,
        swatch: item.currentOption?.swatch,
      ),
      belowContent: expanded
          ? Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                for (int i = 0; i < item.options.length; i++)
                  _optionChip(
                    label: item.options[i].label,
                    selected: item.options[i].value == item.value,
                    highlighted: i == expandedOptionIndex,
                    activeAccent: activeAccent,
                    onTap: () => onPickExpandedOption(i),
                  ),
              ],
            )
          : null,
      onTap: onTap,
    );
  }

  Widget _optionChip({
    required String label,
    required bool selected,
    required bool highlighted,
    required Color activeAccent,
    required VoidCallback onTap,
  }) {
    final Color bg;
    final Color fg;
    final Color borderColor;
    if (highlighted) {
      bg = TesseraColors.focusFg;
      fg = TesseraColors.focusBg;
      borderColor = TesseraColors.focusFg;
    } else if (selected) {
      bg = activeAccent;
      fg = Colors.white;
      borderColor = activeAccent;
    } else {
      bg = focused ? const Color(0xFFDCDCDC) : TesseraColors.cardBg;
      fg = focused ? TesseraColors.focusFg : TesseraColors.fgPrimary;
      borderColor = focused ? const Color(0x33000000) : TesseraColors.border;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: TesseraText.fontFamily,
            fontFamilyFallback: TesseraText.fontFamilyFallback,
            fontSize: 14,
            fontWeight:
                selected || highlighted ? FontWeight.w600 : FontWeight.w400,
            letterSpacing: TesseraText.trackingFor(14),
            color: fg,
          ),
        ),
      ),
    );
  }

  Widget _buildActionRow(SettingActionItem item) {
    final Color chevronColor = item.destructive
        ? (focused ? Colors.white : TesseraColors.destructive)
        : (focused ? TesseraColors.focusFgSecondary : TesseraColors.fgMuted);

    return TesseraSettingRow(
      title: item.title,
      subtitle: item.subtitle,
      leadingIcon: item.icon,
      focused: focused,
      destructive: item.destructive,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (item.trailingLabel != null &&
              item.trailingLabel!.isNotEmpty) ...<Widget>[
            Text(
              item.trailingLabel!,
              style: TesseraText.rowValue(focused: focused),
            ),
            const SizedBox(width: 8),
          ],
          TesseraIcon(
            TesseraIconId.chevronRight,
            size: 16,
            color: chevronColor,
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}
