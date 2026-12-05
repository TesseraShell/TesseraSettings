import '../l10n.dart';
import '../models/setting_item.dart';
import '../models/tv_state.dart';
import '../services/game_telemetry.dart';
import '../services/local_prefs.dart';
import '../theme/settings_theme.dart';
import 'package:tessera_ui/tessera_ui.dart';

enum SettingsCategory {
  picture,
  gaming,
  sound,
  oled,
  hdmi,
  network,
  system,
  extra,
}

class CategoryMeta {
  const CategoryMeta({
    required this.category,
    required this.icon,
    required this.label,
  });

  final SettingsCategory category;
  final TesseraIconId icon;
  final String label;
}

class SettingsCallbacks {
  const SettingsCallbacks({
    required this.setSetting,
    required this.setPictureMode,
    required this.setVolume,
    required this.setMute,
    required this.setVrrForPort,
    required this.setDeepColorForPort,
    required this.set444ForPort,
    required this.setAdjustments,
    required this.setSleepTimer,
    required this.turnOffScreen,
    required this.startPixelCleaning,
    required this.applyPictureToAllInputs,
    required this.resetPictureMode,
    required this.switchInput,
    required this.toggleBtDevice,
    required this.launchGameOptimizer,
    required this.rebootTv,
    required this.setLanguage,
    required this.setAccent,
  });

  final void Function(
    String category,
    String key,
    Object value,
    TvState Function(TvState) optimistic, {
    bool debounce,
  }) setSetting;
  final void Function(String mode) setPictureMode;
  final void Function(int volume) setVolume;
  final void Function(bool muted) setMute;
  final void Function(int portNumber, bool enabled) setVrrForPort;
  final void Function(int portNumber, String deepColor) setDeepColorForPort;
  final void Function(int portNumber, bool enabled) set444ForPort;
  final void Function({bool? grayscale, bool? colorInversion}) setAdjustments;
  final void Function(int minutes) setSleepTimer;
  final void Function() turnOffScreen;
  final void Function() startPixelCleaning;
  final void Function() applyPictureToAllInputs;
  final void Function() resetPictureMode;
  final void Function(String appId) switchInput;
  final void Function(BtAudioDevice device) toggleBtDevice;
  final void Function() launchGameOptimizer;
  final void Function() rebootTv;
  final void Function(String lang) setLanguage;
  final void Function(String accentId) setAccent;
}

class SettingsSections {
  SettingsSections._();

  static List<CategoryMeta> categories(S s) => <CategoryMeta>[
        CategoryMeta(
          category: SettingsCategory.picture,
          icon: TesseraIconId.monitor,
          label: s.catPicture,
        ),
        CategoryMeta(
          category: SettingsCategory.gaming,
          icon: TesseraIconId.gameController,
          label: s.catGame,
        ),
        CategoryMeta(
          category: SettingsCategory.sound,
          icon: TesseraIconId.volumeHigh,
          label: s.catSound,
        ),
        CategoryMeta(
          category: SettingsCategory.oled,
          icon: TesseraIconId.sun,
          label: s.catOled,
        ),
        CategoryMeta(
          category: SettingsCategory.hdmi,
          icon: TesseraIconId.hdmi,
          label: s.catHdmi,
        ),
        CategoryMeta(
          category: SettingsCategory.network,
          icon: TesseraIconId.wifiHigh,
          label: s.catNetwork,
        ),
        CategoryMeta(
          category: SettingsCategory.system,
          icon: TesseraIconId.settings,
          label: s.catSystem,
        ),
        CategoryMeta(
          category: SettingsCategory.extra,
          icon: TesseraIconId.sliders,
          label: s.catExtra,
        ),
      ];

  static List<SettingItem> build(
    SettingsCategory category,
    TvState state,
    GameTelemetry telemetry,
    LocalPrefs prefs,
    S s,
    SettingsCallbacks cb,
  ) {
    switch (category) {
      case SettingsCategory.picture:
        return _picture(state, s, cb);
      case SettingsCategory.gaming:
        return _gaming(state, telemetry, s, cb);
      case SettingsCategory.sound:
        return _sound(state, s, cb);
      case SettingsCategory.oled:
        return _oled(state, s, cb);
      case SettingsCategory.hdmi:
        return _hdmi(state, s, cb);
      case SettingsCategory.network:
        return _network(state, s, cb);
      case SettingsCategory.system:
        return _system(state, s, cb);
      case SettingsCategory.extra:
        return _extra(state, prefs, s, cb);
    }
  }

  static List<SelectorOption> _pictureModeOptions(TvState state, S s) {
    final List<String> modes;
    switch (state.dynamicRange) {
      case 'dolbyHdr':
        modes = <String>[
          'dolbyHdrVivid',
          'dolbyHdrStandard',
          'dolbyHdrCinemaBright',
          'dolbyHdrCinema',
          'dolbyHdrDark',
          'dolbyHdrGame',
          'dolbyHdrFilmMakerMode',
        ];
        break;
      case 'hdr':
        modes = <String>[
          'hdrVivid',
          'hdrStandard',
          'hdrCinemaBright',
          'hdrCinema',
          'hdrGame',
          'hdrFilmMakerMode',
        ];
        break;
      default:
        modes = <String>[
          'vivid',
          'normal',
          'eco',
          'cinema',
          'sports',
          'game',
          'filmMaker',
          'expert1',
          'expert2',
        ];
        break;
    }
    final List<String> list = List<String>.from(modes);
    if (!list.contains(state.pictureMode) && state.pictureMode.isNotEmpty) {
      list.insert(0, state.pictureMode);
    }
    return list
        .map((String m) => SelectorOption(m, s.pictureModeLabel(m)))
        .toList();
  }

  static List<SettingItem> _picture(TvState st, S s, SettingsCallbacks cb) {
    return <SettingItem>[
      SettingSectionHeader(
        'pic_sec_basic',
        s.tr(ru: 'Основное', en: 'Basic', zh: '基础'),
        first: true,
      ),
      SettingSelectorItem(
        id: 'pic_mode',
        title: s.tr(ru: 'Режим', en: 'Mode', zh: '图像模式'),
        icon: TesseraIconId.monitor,
        value: st.pictureMode,
        options: _pictureModeOptions(st, s),
        onChanged: cb.setPictureMode,
      ),
      SettingSliderItem(
        id: 'pic_backlight',
        title: s.tr(ru: 'Яркость OLED', en: 'OLED Brightness', zh: 'OLED 像素亮度'),
        icon: TesseraIconId.sun,
        value: st.backlight,
        min: 0,
        max: 100,
        onChanged: (int v) => cb.setSetting(
          'picture',
          'backlight',
          '$v',
          (TvState cur) => cur.copyWith(backlight: v),
          debounce: true,
        ),
      ),
      SettingSliderItem(
        id: 'pic_contrast',
        title: s.tr(ru: 'Контрастность', en: 'Contrast', zh: '对比度'),
        icon: TesseraIconId.contrast,
        value: st.contrast,
        min: 0,
        max: 100,
        onChanged: (int v) => cb.setSetting(
          'picture',
          'contrast',
          '$v',
          (TvState cur) => cur.copyWith(contrast: v),
          debounce: true,
        ),
      ),
      SettingSliderItem(
        id: 'pic_brightness',
        title: s.tr(ru: 'Уровень чёрного', en: 'Black Level', zh: '黑电平'),
        icon: TesseraIconId.sunDim,
        value: st.brightness,
        min: 0,
        max: 100,
        onChanged: (int v) => cb.setSetting(
          'picture',
          'brightness',
          '$v',
          (TvState cur) => cur.copyWith(brightness: v),
          debounce: true,
        ),
      ),
      SettingSelectorItem(
        id: 'pic_peak',
        title: s.tr(ru: 'Пиковая яркость', en: 'Peak Brightness', zh: '峰值亮度'),
        icon: TesseraIconId.sparkles,
        value: st.peakBrightness,
        options: <SelectorOption>[
          SelectorOption('off', s.levelLabel('off')),
          SelectorOption('low', s.levelLabel('low')),
          SelectorOption('medium', s.levelLabel('medium')),
          SelectorOption('high', s.levelLabel('high')),
        ],
        onChanged: (String v) => cb.setSetting(
          'picture',
          'peakBrightness',
          v,
          (TvState cur) => cur.copyWith(peakBrightness: v),
        ),
      ),
      SettingSelectorItem(
        id: 'pic_dtm',
        title: s.tr(
          ru: 'Тонмаппинг HDR',
          en: 'HDR Tone Mapping',
          zh: 'HDR 色调映射',
        ),
        icon: TesseraIconId.faders,
        value: st.hdrDynamicToneMapping,
        options: <SelectorOption>[
          SelectorOption('off', s.off),
          SelectorOption('on', s.on),
          const SelectorOption('HGIG', 'HGiG'),
        ],
        onChanged: (String v) => cb.setSetting(
          'picture',
          'hdrDynamicToneMapping',
          v,
          (TvState cur) => cur.copyWith(hdrDynamicToneMapping: v),
        ),
      ),
      SettingSectionHeader(
        'pic_sec_color',
        s.tr(ru: 'Цвет', en: 'Color', zh: '色彩'),
      ),
      SettingSliderItem(
        id: 'pic_color',
        title: s.tr(ru: 'Насыщенность', en: 'Color Depth', zh: '色彩深度'),
        icon: TesseraIconId.palette,
        value: st.color,
        min: 0,
        max: 100,
        onChanged: (int v) => cb.setSetting(
          'picture',
          'color',
          '$v',
          (TvState cur) => cur.copyWith(color: v),
          debounce: true,
        ),
      ),
      SettingSliderItem(
        id: 'pic_colortemp',
        title: s.tr(ru: 'Температура', en: 'Color Temperature', zh: '色温'),
        icon: TesseraIconId.sun,
        value: st.colorTemperature,
        min: -50,
        max: 50,
        valueFormatter: s.colorTempLabel,
        onChanged: (int v) => cb.setSetting(
          'picture',
          'colorTemperature',
          '$v',
          (TvState cur) => cur.copyWith(colorTemperature: v),
          debounce: true,
        ),
      ),
      SettingSliderItem(
        id: 'pic_sharpness',
        title: s.tr(ru: 'Чёткость', en: 'Sharpness', zh: '清晰度'),
        icon: TesseraIconId.eye,
        value: st.sharpness,
        min: 0,
        max: 50,
        onChanged: (int v) => cb.setSetting(
          'picture',
          'sharpness',
          '$v',
          (TvState cur) => cur.copyWith(sharpness: v),
          debounce: true,
        ),
      ),
      SettingSliderItem(
        id: 'pic_tint',
        title: s.tr(ru: 'Оттенок', en: 'Tint', zh: '色调'),
        icon: TesseraIconId.sliders,
        value: st.tint,
        min: -50,
        max: 50,
        valueFormatter: (int v) => v == 0 ? '0' : (v > 0 ? 'G$v' : 'R${-v}'),
        onChanged: (int v) => cb.setSetting(
          'picture',
          'tint',
          '$v',
          (TvState cur) => cur.copyWith(tint: v),
          debounce: true,
        ),
      ),
      SettingSelectorItem(
        id: 'pic_gamut',
        title: s.tr(ru: 'Цветовой охват', en: 'Color Gamut', zh: '色域'),
        icon: TesseraIconId.palette,
        value: st.colorGamut,
        options: <SelectorOption>[
          SelectorOption('auto', s.tr(ru: 'Авто', en: 'Auto', zh: '自动')),
          SelectorOption('native', s.tr(ru: 'Исходный', en: 'Native', zh: '原生')),
          SelectorOption(
            'dynamic',
            s.tr(ru: 'Динамический', en: 'Dynamic', zh: '动态'),
          ),
          const SelectorOption('dci-p3', 'DCI-P3'),
          const SelectorOption('adobeRGB', 'Adobe RGB'),
        ],
        onChanged: (String v) => cb.setSetting(
          'picture',
          'colorGamut',
          v,
          (TvState cur) => cur.copyWith(colorGamut: v),
        ),
      ),
      SettingSectionHeader(
        'pic_sec_motion',
        s.tr(ru: 'Движение', en: 'Motion', zh: '动态'),
      ),
      SettingSelectorItem(
        id: 'pic_trumotion',
        title: 'TruMotion',
        icon: TesseraIconId.gauge,
        value: st.truMotionMode,
        options: <SelectorOption>[
          SelectorOption('off', s.truMotionLabel('off')),
          SelectorOption('cinemaClear', s.truMotionLabel('cinemaClear')),
          SelectorOption('natural', s.truMotionLabel('natural')),
          SelectorOption('smooth', s.truMotionLabel('smooth')),
          SelectorOption('user', s.truMotionLabel('user')),
        ],
        onChanged: (String v) => cb.setSetting(
          'picture',
          'truMotionMode',
          v,
          (TvState cur) => cur.copyWith(truMotionMode: v),
        ),
      ),
      if (st.truMotionMode == 'user') ...<SettingItem>[
        SettingSliderItem(
          id: 'pic_tm_judder',
          title: s.tr(ru: 'Дрожание', en: 'De-Judder', zh: '去抖动'),
          icon: TesseraIconId.faders,
          value: st.truMotionJudder,
          min: 0,
          max: 10,
          fastStep: 2,
          onChanged: (int v) => cb.setSetting(
            'picture',
            'truMotionJudder',
            '$v',
            (TvState cur) => cur.copyWith(truMotionJudder: v),
            debounce: true,
          ),
        ),
        SettingSliderItem(
          id: 'pic_tm_blur',
          title: s.tr(ru: 'Размытие', en: 'De-Blur', zh: '去模糊'),
          icon: TesseraIconId.faders,
          value: st.truMotionBlur,
          min: 0,
          max: 10,
          fastStep: 2,
          onChanged: (int v) => cb.setSetting(
            'picture',
            'truMotionBlur',
            '$v',
            (TvState cur) => cur.copyWith(truMotionBlur: v),
            debounce: true,
          ),
        ),
      ],
      SettingToggleItem(
        id: 'pic_realcinema',
        title: s.tr(ru: 'Кинотеатр 24p', en: 'Real Cinema (24p)', zh: '真实影院 24p'),
        icon: TesseraIconId.tv,
        value: st.realCinema,
        onChanged: (bool v) => cb.setSetting(
          'picture',
          'realCinema',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(realCinema: v),
        ),
      ),
      SettingSelectorItem(
        id: 'pic_motionpro',
        title: 'OLED Motion',
        icon: TesseraIconId.lightning,
        value: st.motionProOLED,
        options: <SelectorOption>[
          SelectorOption('off', s.levelLabel('off')),
          SelectorOption('low', s.levelLabel('low')),
          SelectorOption('medium', s.levelLabel('medium')),
          SelectorOption('high', s.levelLabel('high')),
          SelectorOption('auto', s.levelLabel('auto')),
        ],
        onChanged: (String v) => cb.setSetting(
          'picture',
          'motionProOLED',
          v,
          (TvState cur) => cur.copyWith(motionProOLED: v),
        ),
      ),
      SettingSelectorItem(
        id: 'pic_grad',
        title: s.tr(ru: 'Плавная градация', en: 'Smooth Gradation', zh: '平滑渐变'),
        icon: TesseraIconId.sparkles,
        value: st.smoothGradation,
        options: <SelectorOption>[
          SelectorOption('off', s.levelLabel('off')),
          SelectorOption('low', s.levelLabel('low')),
          SelectorOption('medium', s.levelLabel('medium')),
          SelectorOption('high', s.levelLabel('high')),
        ],
        onChanged: (String v) => cb.setSetting(
          'picture',
          'smoothGradation',
          v,
          (TvState cur) => cur.copyWith(smoothGradation: v),
        ),
      ),
      SettingSelectorItem(
        id: 'pic_nr',
        title: s.tr(ru: 'Шумоподавление', en: 'Noise Reduction', zh: '降噪'),
        icon: TesseraIconId.faders,
        value: st.noiseReduction,
        options: <SelectorOption>[
          SelectorOption('off', s.levelLabel('off')),
          SelectorOption('low', s.levelLabel('low')),
          SelectorOption('medium', s.levelLabel('medium')),
          SelectorOption('high', s.levelLabel('high')),
          SelectorOption('auto', s.levelLabel('auto')),
        ],
        onChanged: (String v) => cb.setSetting(
          'picture',
          'noiseReduction',
          v,
          (TvState cur) => cur.copyWith(noiseReduction: v),
        ),
      ),
      SettingSectionHeader(
        'pic_sec_screen',
        s.tr(ru: 'Экран', en: 'Display', zh: '显示'),
      ),
      SettingSelectorItem(
        id: 'pic_aspect',
        title: s.tr(ru: 'Формат экрана', en: 'Aspect Ratio', zh: '画面比例'),
        icon: TesseraIconId.frameCorners,
        value: st.aspectRatio,
        options: <SelectorOption>[
          SelectorOption('16x9', s.aspectRatioLabel('16x9')),
          SelectorOption('just_scan', s.aspectRatioLabel('just_scan')),
          SelectorOption('original', s.aspectRatioLabel('original')),
          SelectorOption('full_wide', s.aspectRatioLabel('full_wide')),
          SelectorOption('4x3', s.aspectRatioLabel('4x3')),
          SelectorOption('zoom', s.aspectRatioLabel('zoom')),
        ],
        onChanged: (String v) => cb.setSetting(
          'picture',
          'aspectRatio',
          v,
          (TvState cur) => cur.copyWith(aspectRatio: v),
        ),
      ),
      SettingToggleItem(
        id: 'pic_filmmaker_auto',
        title: s.tr(
          ru: 'Авто FILMMAKER MODE',
          en: 'Auto FILMMAKER MODE',
          zh: '自动开启电影制作人模式',
        ),
        icon: TesseraIconId.sparkles,
        value: st.filmMakerModeAuto,
        onChanged: (bool v) => cb.setSetting(
          'picture',
          'filmMakerMode',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(filmMakerModeAuto: v),
        ),
      ),
      SettingSelectorItem(
        id: 'pic_energy',
        title: s.tr(ru: 'Энергосбережение', en: 'Energy Saving', zh: '节能'),
        icon: TesseraIconId.sunDim,
        value: st.energySaving,
        options: <SelectorOption>[
          SelectorOption('off', s.levelLabel('off')),
          SelectorOption('auto', s.levelLabel('auto')),
          SelectorOption('min', s.levelLabel('min')),
          SelectorOption('med', s.levelLabel('med')),
          SelectorOption('max', s.levelLabel('max')),
        ],
        onChanged: (String v) => cb.setSetting(
          'picture',
          'energySaving',
          v,
          (TvState cur) => cur.copyWith(energySaving: v),
        ),
      ),
      SettingToggleItem(
        id: 'pic_eyecare',
        title: s.tr(ru: 'Защита глаз', en: 'Eye Comfort', zh: '护眼模式'),
        icon: TesseraIconId.eye,
        value: st.eyeComfortMode,
        onChanged: (bool v) => cb.setSetting(
          'picture',
          'eyeComfortMode',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(eyeComfortMode: v),
        ),
      ),
      const SettingSpacerItem('pic_sp_actions', height: 18),
      SettingActionItem(
        id: 'pic_apply_all',
        title: s.tr(
          ru: 'Применить ко всем входам',
          en: 'Apply to All Inputs',
          zh: '应用到所有输入',
        ),
        icon: TesseraIconId.check,
        onPressed: cb.applyPictureToAllInputs,
      ),
      SettingActionItem(
        id: 'pic_reset',
        title: s.tr(ru: 'Сбросить режим', en: 'Reset Picture Mode', zh: '重置图像模式'),
        subtitle: s.pictureModeLabel(st.pictureMode),
        icon: TesseraIconId.refresh,
        confirmPrompt: s.tr(
          ru: 'Сбросить настройки текущего режима изображения?',
          en: 'Reset all settings for this picture mode?',
          zh: '确定重置当前图像模式的所有设置吗？',
        ),
        destructive: true,
        onPressed: cb.resetPictureMode,
      ),
    ];
  }

  static List<SettingItem> _gaming(
    TvState st,
    GameTelemetry telemetry,
    S s,
    SettingsCallbacks cb,
  ) {
    final List<SettingItem> items = <SettingItem>[
      SettingGameTelemetryItem(
        id: 'game_telemetry_hud',
        telemetry: telemetry,
        dynamicRange: st.dynamicRange,
        inputOptimization: st.inputOptimization,
        allmEnabled: st.enableALLM,
      ),
      SettingSectionHeader(
        'game_sec_core',
        s.tr(ru: 'Оптимизатор игр', en: 'Game Optimizer', zh: '游戏优化器'),
        first: true,
      ),
      SettingToggleItem(
        id: 'game_opt',
        title: s.tr(ru: 'Оптимизатор игр', en: 'Game Optimizer', zh: '游戏优化器'),
        icon: TesseraIconId.gameController,
        value: st.gameOptimization,
        onChanged: (bool v) => cb.setSetting(
          'other',
          'gameOptimization',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(gameOptimization: v),
        ),
      ),
      SettingSelectorItem(
        id: 'game_input_delay',
        title: s.tr(ru: 'Задержка ввода', en: 'Input Delay', zh: '输入延迟'),
        icon: TesseraIconId.lightning,
        value: st.inputOptimization,
        options: <SelectorOption>[
          SelectorOption(
            'auto',
            s.tr(ru: 'Стандарт', en: 'Standard', zh: '标准'),
          ),
          SelectorOption('on', s.tr(ru: 'Ускорение', en: 'Boost', zh: '增强')),
        ],
        onChanged: (String v) => cb.setSetting(
          'other',
          'inputOptimization',
          v,
          (TvState cur) => cur.copyWith(inputOptimization: v),
        ),
      ),
      SettingToggleItem(
        id: 'game_144hz',
        title: s.tr(ru: 'Режим 144 Гц', en: '144Hz Mode', zh: '144Hz 模式'),
        subtitle: s.tr(
          ru: '4K 144 Гц для ПК',
          en: '4K 144Hz for PC',
          zh: 'PC 4K 144Hz 支持',
        ),
        icon: TesseraIconId.gauge,
        value: st.enable144HzBooster,
        onChanged: (bool v) => cb.setSetting(
          'other',
          'enable144HzBooster',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(enable144HzBooster: v),
        ),
      ),
      SettingToggleItem(
        id: 'game_freesync',
        title: 'AMD FreeSync Premium',
        icon: TesseraIconId.gauge,
        value: st.freesync,
        onChanged: (bool v) => cb.setSetting(
          'other',
          'freesync',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(freesync: v),
        ),
      ),
      SettingToggleItem(
        id: 'game_allm',
        title: 'ALLM',
        subtitle: s.tr(
          ru: 'Автоигровой режим',
          en: 'Auto Low Latency Mode',
          zh: '自动低延迟模式',
        ),
        icon: TesseraIconId.lightning,
        value: st.enableALLM,
        onChanged: (bool v) => cb.setSetting(
          'other',
          'enableALLM',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(enableALLM: v),
        ),
      ),
      SettingToggleItem(
        id: 'game_qms',
        title: 'QMS-VRR',
        subtitle: s.tr(
          ru: 'Смена частоты кадров без чёрного экрана',
          en: 'Seamless frame rate switching',
          zh: '无缝切换帧率，无黑屏闪烁',
        ),
        icon: TesseraIconId.sparkles,
        value: st.qmsVrr,
        onChanged: (bool v) => cb.setSetting(
          'other',
          'qmsVrr',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(qmsVrr: v),
        ),
      ),
      SettingToggleItem(
        id: 'game_dv_pc',
        title: s.tr(
          ru: 'Dolby Vision для ПК',
          en: 'Dolby Vision PC',
          zh: 'PC 杜比视界',
        ),
        icon: TesseraIconId.monitor,
        value: st.enableDolbyVisionPC,
        onChanged: (bool v) => cb.setSetting(
          'other',
          'enableDolbyVisionPC',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(enableDolbyVisionPC: v),
        ),
      ),
      SettingToggleItem(
        id: 'game_hgig',
        title: 'HGiG',
        subtitle: s.tr(
          ru: 'Точный HDR в играх',
          en: 'Accurate HDR for games',
          zh: '游戏 HDR 精准映射',
        ),
        icon: TesseraIconId.contrast,
        value: st.hdrDynamicToneMapping == 'HGIG',
        onChanged: (bool v) {
          final String next = v ? 'HGIG' : 'on';
          cb.setSetting(
            'picture',
            'hdrDynamicToneMapping',
            next,
            (TvState cur) => cur.copyWith(hdrDynamicToneMapping: next),
          );
        },
      ),
      SettingToggleItem(
        id: 'game_ai_sound',
        title: s.tr(ru: 'Игровой звук AI', en: 'AI Game Sound', zh: 'AI 游戏音效'),
        icon: TesseraIconId.volumeHigh,
        value: st.aiGameSound,
        onChanged: (bool v) => cb.setSetting(
          'sound',
          'aigamesound',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(aiGameSound: v),
        ),
      ),
      SettingSectionHeader(
        'game_sec_vrr_ports',
        s.tr(ru: 'VRR и G-Sync по портам', en: 'VRR & G-Sync by Port', zh: '按端口配置 VRR 与 G-Sync'),
      ),
    ];

    for (final HdmiPortState port in st.hdmiPorts) {
      final String sub = port.detectedDevice.isNotEmpty
          ? port.detectedDevice
          : (port.connected ? s.connected : s.disconnected);
      items.add(
        SettingToggleItem(
          id: 'game_vrr_hdmi${port.portNumber}',
          title: 'HDMI ${port.portNumber}',
          subtitle: sub,
          icon: TesseraIconId.hdmi,
          value: port.vrrEnabled,
          onChanged: (bool v) => cb.setVrrForPort(port.portNumber, v),
        ),
      );
    }

    items.addAll(<SettingItem>[
      SettingSectionHeader(
        'game_sec_visual',
        s.tr(ru: 'Игровая картинка', en: 'Game Picture', zh: '游戏画面'),
      ),
      SettingSelectorItem(
        id: 'game_genre',
        title: s.tr(ru: 'Жанр', en: 'Genre', zh: '游戏类型'),
        icon: TesseraIconId.gameController,
        value: st.gameGenre,
        options: <SelectorOption>[
          SelectorOption(
            'Standard',
            s.tr(ru: 'Стандарт', en: 'Standard', zh: '标准'),
          ),
          const SelectorOption('FPS', 'FPS'),
          const SelectorOption('RPG', 'RPG'),
          const SelectorOption('RTS', 'RTS'),
          SelectorOption('Sports', s.tr(ru: 'Спорт', en: 'Sports', zh: '体育')),
          SelectorOption('USER', s.tr(ru: 'Пользователь', en: 'User', zh: '自定义')),
        ],
        onChanged: (String v) => cb.setSetting(
          'other',
          'gameGenre',
          v,
          (TvState cur) => cur.copyWith(gameGenre: v),
        ),
      ),
      SettingSliderItem(
        id: 'game_black_stab',
        title: s.tr(ru: 'Стабилизатор чёрного', en: 'Black Stabilizer', zh: '黑色稳定器'),
        icon: TesseraIconId.contrast,
        value: st.blackStabilizer,
        min: 0,
        max: 20,
        fastStep: 2,
        onChanged: (int v) => cb.setSetting(
          'other',
          'blackStabilizer',
          v,
          (TvState cur) => cur.copyWith(blackStabilizer: v),
          debounce: true,
        ),
      ),
      SettingSliderItem(
        id: 'game_white_stab',
        title: s.tr(ru: 'Стабилизатор белого', en: 'White Stabilizer', zh: '白色稳定器'),
        icon: TesseraIconId.sun,
        value: st.whiteStabilizer,
        min: 0,
        max: 20,
        fastStep: 2,
        onChanged: (int v) => cb.setSetting(
          'other',
          'whiteStabilizer',
          v,
          (TvState cur) => cur.copyWith(whiteStabilizer: v),
          debounce: true,
        ),
      ),
      SettingSliderItem(
        id: 'game_dark_areas',
        title: s.tr(
          ru: 'Коррекция тёмных областей',
          en: 'Fine Tune Dark Areas',
          zh: '微调暗区',
        ),
        subtitle: s.tr(
          ru: 'Гамма тёмных сцен при VRR',
          en: 'Adjusts dark scenes with VRR',
          zh: '优化 VRR 暗部灰阶',
        ),
        icon: TesseraIconId.moon,
        value: st.lowLevelAdjustment,
        min: -30,
        max: 30,
        fastStep: 5,
        valueFormatter: s.signedIntLabel,
        onChanged: (int v) => cb.setSetting(
          'other',
          'lowLevelAdjustment',
          v,
          (TvState cur) => cur.copyWith(lowLevelAdjustment: v),
          debounce: true,
        ),
      ),
      SettingSelectorItem(
        id: 'game_darkmode',
        title: s.tr(ru: 'Тёмная комната', en: 'Dark Room Mode', zh: '暗室模式'),
        icon: TesseraIconId.moon,
        value: st.darkMode,
        options: <SelectorOption>[
          SelectorOption('off', s.off),
          SelectorOption('level1', s.tr(ru: 'Уровень 1', en: 'Level 1', zh: '等级 1')),
          SelectorOption('level2', s.tr(ru: 'Уровень 2', en: 'Level 2', zh: '等级 2')),
        ],
        onChanged: (String v) => cb.setSetting(
          'other',
          'darkMode',
          v,
          (TvState cur) => cur.copyWith(darkMode: v),
        ),
      ),
      SettingSelectorItem(
        id: 'game_bluelight',
        title: s.tr(ru: 'Снижение синего', en: 'Reduce Blue Light', zh: '低蓝光'),
        icon: TesseraIconId.eye,
        value: st.blueLight,
        options: <SelectorOption>[
          SelectorOption('off', s.off),
          SelectorOption('level1', s.tr(ru: 'Уровень 1', en: 'Level 1', zh: '等级 1')),
          SelectorOption('level2', s.tr(ru: 'Уровень 2', en: 'Level 2', zh: '等级 2')),
        ],
        onChanged: (String v) => cb.setSetting(
          'other',
          'blueLight',
          v,
          (TvState cur) => cur.copyWith(blueLight: v),
        ),
      ),
      SettingSelectorItem(
        id: 'game_ratio',
        title: s.tr(ru: 'Формат экрана', en: 'Wide Aspect Ratio', zh: '宽屏比例'),
        icon: TesseraIconId.frameCorners,
        value: st.gameScreenRatio,
        options: const <SelectorOption>[
          SelectorOption('16:9', '16:9'),
          SelectorOption('21:9', '21:9'),
          SelectorOption('32:9', '32:9'),
        ],
        onChanged: (String v) => cb.setSetting(
          'other',
          'gameScreenRatio',
          v,
          (TvState cur) => cur.copyWith(gameScreenRatio: v),
        ),
      ),
      if (st.gameScreenRatio != '16:9')
        SettingSelectorItem(
          id: 'game_screen_pos',
          title: s.tr(ru: 'Положение экрана', en: 'Screen Position', zh: '画面位置'),
          icon: TesseraIconId.frameCorners,
          value: st.gameScreenPosition,
          options: <SelectorOption>[
            SelectorOption('top', s.tr(ru: 'Сверху', en: 'Top', zh: '顶部')),
            SelectorOption('middle', s.tr(ru: 'По центру', en: 'Center', zh: '居中')),
            SelectorOption('bottom', s.tr(ru: 'Снизу', en: 'Bottom', zh: '底部')),
          ],
          onChanged: (String v) => cb.setSetting(
            'other',
            'gameScreenPosition',
            v,
            (TvState cur) => cur.copyWith(gameScreenPosition: v),
          ),
        ),
      const SettingSpacerItem('game_sp_lg', height: 18),
      SettingActionItem(
        id: 'game_open_lg',
        title: s.tr(ru: 'Панель игр LG', en: 'LG Game Dashboard', zh: 'LG 游戏控制面板'),
        subtitle: s.tr(
          ru: 'Системная панель LG',
          en: 'Open LG overlay',
          zh: '打开 LG 游戏面板',
        ),
        icon: TesseraIconId.launch,
        onPressed: cb.launchGameOptimizer,
      ),
    ]);

    return items;
  }

  static List<SettingItem> _sound(TvState st, S s, SettingsCallbacks cb) {
    final List<String> outputs = <String>[
      'tv_speaker',
      'external_arc',
      'external_optical',
      'bt_soundbar',
      'tv_speaker_external_arc',
      'tv_speaker_optical_arc',
      'tv_speaker_bluetooth',
      'headphone',
      'lineout',
    ];
    if (!outputs.contains(st.soundOutput) && st.soundOutput.isNotEmpty) {
      outputs.insert(0, st.soundOutput);
    }

    final List<String> modes = <String>[
      'standard',
      'movie',
      'music',
      'sports',
      'news',
      'game',
      'aiSoundPlus',
    ];
    if (!modes.contains(st.soundMode) && st.soundMode.isNotEmpty) {
      modes.insert(0, st.soundMode);
    }

    final List<SettingItem> items = <SettingItem>[
      SettingSectionHeader(
        'snd_sec_out',
        s.tr(ru: 'Громкость и вывод', en: 'Volume & Output', zh: '音量与输出'),
        first: true,
      ),
      SettingSliderItem(
        id: 'snd_vol',
        title: s.tr(ru: 'Громкость', en: 'Volume', zh: '音量'),
        icon: st.muted ? TesseraIconId.volumeX : TesseraIconId.volumeHigh,
        value: st.volume,
        min: 0,
        max: 100,
        fastStep: 5,
        onChanged: cb.setVolume,
      ),
      SettingToggleItem(
        id: 'snd_mute',
        title: s.tr(ru: 'Без звука', en: 'Mute', zh: '静音'),
        icon: TesseraIconId.volumeX,
        value: st.muted,
        onChanged: cb.setMute,
      ),
      SettingSelectorItem(
        id: 'snd_output',
        title: s.tr(ru: 'Выход звука', en: 'Sound Out', zh: '声音输出'),
        icon: TesseraIconId.speakerHifi,
        value: st.soundOutput,
        options: outputs
            .map((String o) => SelectorOption(o, s.soundOutputLabel(o)))
            .toList(),
        onChanged: (String v) => cb.setSetting(
          'sound',
          'soundOutput',
          v,
          (TvState cur) => cur.copyWith(soundOutput: v),
        ),
      ),
      SettingSelectorItem(
        id: 'snd_mode',
        title: s.tr(ru: 'Режим звука', en: 'Sound Mode', zh: '声音模式'),
        icon: TesseraIconId.faders,
        value: st.soundMode,
        options: modes
            .map((String m) => SelectorOption(m, s.soundModeLabel(m)))
            .toList(),
        onChanged: (String v) => cb.setSetting(
          'sound',
          'soundMode',
          v,
          (TvState cur) => cur.copyWith(soundMode: v),
        ),
      ),
      SettingSectionHeader(
        'snd_sec_adv',
        s.tr(ru: 'Обработка', en: 'Processing', zh: '音效处理'),
      ),
      SettingToggleItem(
        id: 'snd_atmos',
        title: 'Dolby Atmos',
        icon: TesseraIconId.sparkles,
        value: st.supportAtmos,
        onChanged: (bool v) => cb.setSetting(
          'sound',
          'supportATMOS',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(supportAtmos: v),
        ),
      ),
      SettingToggleItem(
        id: 'snd_earc',
        title: 'eARC',
        subtitle: s.tr(
          ru: 'Звук без сжатия через HDMI 2',
          en: 'Uncompressed audio via HDMI 2',
          zh: '通过 HDMI 2 传输无损音频',
        ),
        icon: TesseraIconId.hdmi,
        value: st.eArcSupport,
        onChanged: (bool v) => cb.setSetting(
          'sound',
          'eArcSupport',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(eArcSupport: v),
        ),
      ),
      SettingSelectorItem(
        id: 'snd_digital',
        title: s.tr(ru: 'Цифровой вывод', en: 'Digital Output', zh: '数字声音输出'),
        icon: TesseraIconId.sliders,
        value: st.soundOutputDigital,
        options: <SelectorOption>[
          SelectorOption('auto', s.tr(ru: 'Авто', en: 'Auto', zh: '自动')),
          SelectorOption(
            'passThrough',
            s.tr(ru: 'Сквозной', en: 'Pass Through', zh: '透传'),
          ),
          const SelectorOption('pcm', 'PCM'),
        ],
        onChanged: (String v) => cb.setSetting(
          'sound',
          'soundOutputDigital',
          v,
          (TvState cur) => cur.copyWith(soundOutputDigital: v),
        ),
      ),
      SettingToggleItem(
        id: 'snd_avbypass',
        title: s.tr(ru: 'Обход AV-синхронизации', en: 'AV Sync Bypass', zh: '音画同步直通'),
        subtitle: s.tr(
          ru: 'Минимальная задержка звука',
          en: 'Lower audio delay',
          zh: '降低音频延迟',
        ),
        icon: TesseraIconId.lightning,
        value: st.avSyncBypass,
        onChanged: (bool v) => cb.setSetting(
          'sound',
          'avSyncBypass',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(avSyncBypass: v),
        ),
      ),
      SettingSliderItem(
        id: 'snd_balance',
        title: s.tr(ru: 'Баланс', en: 'Balance', zh: '左右平衡'),
        icon: TesseraIconId.faders,
        value: st.audioBalance,
        min: -50,
        max: 50,
        valueFormatter: (int v) => v == 0 ? '0' : (v > 0 ? 'R$v' : 'L${-v}'),
        onChanged: (int v) => cb.setSetting(
          'sound',
          'audioBalance',
          '$v',
          (TvState cur) => cur.copyWith(audioBalance: v),
          debounce: true,
        ),
      ),
      SettingToggleItem(
        id: 'snd_autovol',
        title: s.tr(ru: 'Автогромкость', en: 'Auto Volume', zh: '自动音量'),
        icon: TesseraIconId.volumeHigh,
        value: st.autoVolume,
        onChanged: (bool v) => cb.setSetting(
          'sound',
          'autoVolume',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(autoVolume: v),
        ),
      ),
      SettingSelectorItem(
        id: 'snd_clearvoice',
        title: s.tr(ru: 'Усиление голоса', en: 'Clear Voice', zh: '清晰语音'),
        icon: TesseraIconId.speakerHifi,
        value: st.clearVoice,
        options: <SelectorOption>[
          SelectorOption('off', s.off),
          SelectorOption('level1', s.levelLabel('level1')),
          SelectorOption('level2', s.levelLabel('level2')),
          SelectorOption('level3', s.levelLabel('level3')),
        ],
        onChanged: (String v) => cb.setSetting(
          'sound',
          'clearVoice',
          v,
          (TvState cur) => cur.copyWith(clearVoice: v),
        ),
      ),
      SettingSelectorItem(
        id: 'snd_install',
        title: s.tr(ru: 'Установка ТВ', en: 'Installation', zh: '安装方式'),
        icon: TesseraIconId.tv,
        value: st.tvSetupConfiguration,
        options: <SelectorOption>[
          SelectorOption('stand', s.tr(ru: 'На подставке', en: 'Stand', zh: '座装')),
          SelectorOption(
            'wall_mount',
            s.tr(ru: 'На стене', en: 'Wall Mount', zh: '壁挂'),
          ),
        ],
        onChanged: (String v) => cb.setSetting(
          'sound',
          'tvSetupConfiguration',
          v,
          (TvState cur) => cur.copyWith(tvSetupConfiguration: v),
        ),
      ),
      SettingToggleItem(
        id: 'snd_power',
        title: s.tr(ru: 'Звук включения', en: 'Startup Sound', zh: '开机提示音'),
        icon: TesseraIconId.power,
        value: st.tvPowerSound,
        onChanged: (bool v) => cb.setSetting(
          'sound',
          'tvPowerSound',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(tvPowerSound: v),
        ),
      ),
    ];

    if (st.btDevices.isNotEmpty) {
      items.add(const SettingSectionHeader('snd_sec_bt', 'Bluetooth'));
      for (final BtAudioDevice dev in st.btDevices) {
        items.add(
          SettingActionItem(
            id: 'snd_bt_${dev.address}',
            title: dev.name,
            subtitle: dev.connected ? s.connected : dev.address,
            icon: TesseraIconId.bluetooth,
            trailingLabel: dev.connected ? s.disconnect : s.connect,
            onPressed: () => cb.toggleBtDevice(dev),
          ),
        );
      }
    }

    return items;
  }

  static List<SettingItem> _oled(TvState st, S s, SettingsCallbacks cb) {
    return <SettingItem>[
      SettingInfoCardItem(
        id: 'oled_info',
        rows: <InfoRowData>[
          InfoRowData(
            s.tr(ru: 'Наработка панели', en: 'Panel Hours', zh: '面板使用时长'),
            s.panelHoursLabel(st.panelUsageMinutes),
          ),
          InfoRowData(s.tr(ru: 'Модель', en: 'Model', zh: '型号'), st.modelName),
        ],
      ),
      SettingActionItem(
        id: 'oled_screen_off',
        title: s.tr(ru: 'Выключить экран', en: 'Turn Off Display', zh: '关闭屏幕'),
        subtitle: s.tr(
          ru: 'OLED-панель погаснет, звук останется',
          en: 'Turns off the OLED panel while audio continues',
          zh: '关闭 OLED 屏幕，保留声音播放',
        ),
        icon: TesseraIconId.sunDim,
        onPressed: cb.turnOffScreen,
      ),
      SettingSectionHeader(
        'oled_sec_protect',
        s.tr(ru: 'Защита панели', en: 'Panel Care', zh: '面板保护'),
      ),
      SettingToggleItem(
        id: 'oled_shift',
        title: s.tr(ru: 'Сдвиг пикселей', en: 'Pixel Shift', zh: '屏幕位移'),
        subtitle: s.tr(
          ru: 'Плавное смещение картинки для защиты матрицы',
          en: 'Subtle image shift to prevent burn-in',
          zh: '轻微移动画面以防止烧屏',
        ),
        icon: TesseraIconId.shieldCheck,
        value: st.screenShift,
        onChanged: (bool v) => cb.setSetting(
          'picture',
          'screenShift',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(screenShift: v),
        ),
      ),
      SettingSelectorItem(
        id: 'oled_logo',
        title: s.tr(ru: 'Яркость логотипов', en: 'Logo Brightness', zh: '调整徽标亮度'),
        icon: TesseraIconId.sunDim,
        value: st.logoLuminanceAdjust,
        options: <SelectorOption>[
          SelectorOption('off', s.off),
          SelectorOption('light', s.tr(ru: 'Низкая', en: 'Low', zh: '低')),
          SelectorOption('strong', s.tr(ru: 'Высокая', en: 'High', zh: '高')),
        ],
        onChanged: (String v) => cb.setSetting(
          'picture',
          'logoLuminanceAdjust',
          v,
          (TvState cur) => cur.copyWith(logoLuminanceAdjust: v),
        ),
      ),
      SettingSelectorItem(
        id: 'oled_care_mode',
        title: s.tr(ru: 'Режим заботы OLED', en: 'OLED Care Mode', zh: 'OLED 护屏模式'),
        icon: TesseraIconId.eye,
        value: st.oledCareMode,
        options: <SelectorOption>[
          SelectorOption('off', s.off),
          SelectorOption('comfortCare', s.tr(ru: 'Комфорт', en: 'Comfort', zh: '舒适')),
          SelectorOption('cinemaCare', s.tr(ru: 'Кинотеатр', en: 'Theater', zh: '影院')),
          SelectorOption('kidsCare', s.tr(ru: 'Детский', en: 'Kids', zh: '儿童')),
        ],
        onChanged: (String v) => cb.setSetting(
          'other',
          'oledCareMode',
          v,
          (TvState cur) => cur.copyWith(oledCareMode: v),
        ),
      ),
      SettingSectionHeader(
        'oled_sec_clean',
        s.tr(ru: 'Очистка пикселей', en: 'Pixel Cleaning', zh: '像素清理'),
      ),
      SettingToggleItem(
        id: 'oled_sched_clean',
        title: s.tr(ru: 'После выключения ТВ', en: 'Run on Standby', zh: '待机时自动运行'),
        subtitle: s.tr(
          ru: 'Запустится при переходе в ожидание',
          en: 'Runs automatically on next standby',
          zh: '下次关机待机时自动执行',
        ),
        icon: TesseraIconId.clock,
        value: st.scheduledPixelCleaning,
        onChanged: (bool v) => cb.setSetting(
          'picture',
          'scheduledPixelCleaning',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(scheduledPixelCleaning: v),
        ),
      ),
      SettingActionItem(
        id: 'oled_clean_now',
        title: s.tr(ru: 'Запустить очистку сейчас', en: 'Start Pixel Cleaning', zh: '立即开始像素清理'),
        subtitle: s.tr(
          ru: 'ТВ перейдёт в ожидание на ~10 мин',
          en: 'TV stays in standby for ~10 min',
          zh: '电视将待机约 10 分钟',
        ),
        icon: TesseraIconId.sparkles,
        confirmPrompt: s.tr(
          ru: 'Перевести ТВ в ожидание и начать очистку пикселей (~10 мин)?',
          en: 'Put TV into standby and start Pixel Cleaning (~10 min)?',
          zh: '确定让电视进入待机并开始像素清理（约 10 分钟）吗？',
        ),
        destructive: true,
        onPressed: cb.startPixelCleaning,
      ),
    ];
  }

  static List<SettingItem> _hdmi(TvState st, S s, SettingsCallbacks cb) {
    final List<SettingItem> items = <SettingItem>[
      SettingSectionHeader(
        'hdmi_sec_cec',
        s.tr(ru: 'SIMPLINK и пульт', en: 'SIMPLINK & Remote', zh: 'SIMPLINK 与遥控器'),
        first: true,
      ),
      SettingToggleItem(
        id: 'hdmi_simplink',
        title: 'SIMPLINK (HDMI-CEC)',
        icon: TesseraIconId.hdmi,
        value: st.simplinkEnable,
        onChanged: (bool v) => cb.setSetting(
          'other',
          'simplinkEnable',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(simplinkEnable: v),
        ),
      ),
      SettingToggleItem(
        id: 'hdmi_autopower',
        title: s.tr(ru: 'Синхронизация питания', en: 'Auto Power Sync', zh: '自动电源同步'),
        icon: TesseraIconId.power,
        value: st.simplinkAutoPowerOn,
        onChanged: (bool v) => cb.setSetting(
          'other',
          'simplinkAutoPowerOn',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(simplinkAutoPowerOn: v),
        ),
      ),
      SettingSelectorItem(
        id: 'hdmi_ptr_speed',
        title: s.tr(ru: 'Скорость указателя', en: 'Pointer Speed', zh: '指针速度'),
        icon: TesseraIconId.gauge,
        value: st.pointerSpeed,
        options: <SelectorOption>[
          SelectorOption('slow', s.tr(ru: 'Медленно', en: 'Slow', zh: '慢')),
          SelectorOption('normal', s.tr(ru: 'Обычно', en: 'Normal', zh: '正常')),
          SelectorOption('fast', s.tr(ru: 'Быстро', en: 'Fast', zh: '快')),
        ],
        onChanged: (String v) => cb.setSetting(
          'option',
          'pointerSpeed',
          v,
          (TvState cur) => cur.copyWith(pointerSpeed: v),
        ),
      ),
      SettingSelectorItem(
        id: 'hdmi_ptr_size',
        title: s.tr(ru: 'Размер указателя', en: 'Pointer Size', zh: '指针大小'),
        icon: TesseraIconId.frameCorners,
        value: st.pointerSize,
        options: <SelectorOption>[
          SelectorOption('small', s.tr(ru: 'Малый', en: 'Small', zh: '小')),
          SelectorOption('medium', s.tr(ru: 'Средний', en: 'Medium', zh: '中')),
          SelectorOption('large', s.tr(ru: 'Крупный', en: 'Large', zh: '大')),
        ],
        onChanged: (String v) => cb.setSetting(
          'option',
          'pointerSize',
          v,
          (TvState cur) => cur.copyWith(pointerSize: v),
        ),
      ),
    ];

    for (final HdmiPortState port in st.hdmiPorts) {
      final String title = port.detectedDevice.isNotEmpty
          ? port.detectedDevice
          : port.label;
      items.addAll(<SettingItem>[
        SettingSectionHeader(
          'hdmi_sec_p${port.portNumber}',
          'HDMI ${port.portNumber}',
        ),
        SettingActionItem(
          id: 'hdmi_switch_${port.portNumber}',
          title: title,
          subtitle: port.connected ? s.connected : s.disconnected,
          icon: TesseraIconId.launch,
          trailingLabel: s.switchTo,
          onPressed: () => cb.switchInput(port.appId),
        ),
        SettingSelectorItem(
          id: 'hdmi_deep_${port.portNumber}',
          title: 'HDMI Deep Color',
          icon: TesseraIconId.palette,
          value: port.deepColor,
          options: <SelectorOption>[
            SelectorOption('off', s.off),
            const SelectorOption('4k', '4K'),
            const SelectorOption('8k', '8K'),
          ],
          onChanged: (String v) => cb.setDeepColorForPort(port.portNumber, v),
        ),
        SettingToggleItem(
          id: 'hdmi_444_${port.portNumber}',
          title: '4:4:4 Pass Through',
          subtitle: s.tr(
            ru: 'Чёткий текст с ПК',
            en: 'Full chroma for PC text',
            zh: 'PC 全色度清晰显示',
          ),
          icon: TesseraIconId.monitor,
          value: port.passThrough444,
          onChanged: (bool v) => cb.set444ForPort(port.portNumber, v),
        ),
      ]);
    }

    return items;
  }

  static List<SettingItem> _network(TvState st, S s, SettingsCallbacks cb) {
    final String netTypeLabel = st.networkType == 'wired'
        ? 'Ethernet'
        : (st.networkType == 'wifi'
            ? 'Wi-Fi${st.wifiSsid.isNotEmpty ? ' · ${st.wifiSsid}' : ''}'
            : s.disconnected);
    final String freqInfo = st.wifiFreqMhz.isNotEmpty
        ? '${st.wifiFreqMhz} MHz${st.wifiChannel.isNotEmpty ? ' · Ch ${st.wifiChannel}' : ''}'
        : '—';

    return <SettingItem>[
      SettingInfoCardItem(
        id: 'net_info',
        rows: <InfoRowData>[
          InfoRowData(
            s.tr(ru: 'Подключение', en: 'Connection', zh: '连接方式'),
            netTypeLabel,
          ),
          if (st.networkType == 'wifi' && st.wifiFreqMhz.isNotEmpty)
            InfoRowData(
              s.tr(ru: 'Частота', en: 'Frequency', zh: '频段'),
              freqInfo,
            ),
          InfoRowData('IPv4', st.ipAddress),
          InfoRowData(s.tr(ru: 'Шлюз', en: 'Gateway', zh: '网关'), st.gateway),
          InfoRowData('DNS', st.dns),
          if (st.ipv6Address.isNotEmpty) InfoRowData('IPv6', st.ipv6Address),
          InfoRowData(s.tr(ru: 'Имя ТВ', en: 'TV Name', zh: '电视名称'), st.deviceName),
        ],
      ),
      SettingSectionHeader(
        'net_sec_opts',
        s.tr(ru: 'Параметры', en: 'Options', zh: '选项'),
      ),
      SettingToggleItem(
        id: 'net_wol',
        title: s.tr(ru: 'Включение по сети', en: 'Wake on LAN', zh: '网络唤醒'),
        subtitle: s.tr(
          ru: 'Пробуждение по Wi-Fi или Ethernet',
          en: 'Wake over Wi-Fi or Ethernet',
          zh: '通过 Wi-Fi 或有线网络唤醒电视',
        ),
        icon: TesseraIconId.power,
        value: st.wolEnabled,
        onChanged: (bool v) => cb.setSetting(
          'network',
          'wolwowlOnOff',
          v ? 'true' : 'false',
          (TvState cur) => cur.copyWith(wolEnabled: v),
        ),
      ),
      SettingToggleItem(
        id: 'net_mobile',
        title: s.tr(ru: 'Доступ с мобильных', en: 'Mobile Access', zh: '移动设备访问'),
        icon: TesseraIconId.wifiHigh,
        value: st.allowMobileAccess,
        onChanged: (bool v) => cb.setSetting(
          'network',
          'allowMobileDeviceAccess',
          v,
          (TvState cur) => cur.copyWith(allowMobileAccess: v),
        ),
      ),
      SettingToggleItem(
        id: 'net_ipv6',
        title: 'IPv6',
        icon: TesseraIconId.globe,
        value: st.ipv6Enabled,
        onChanged: (bool v) => cb.setSetting(
          'network',
          'ipv6Enable',
          v ? 'true' : 'false',
          (TvState cur) => cur.copyWith(ipv6Enabled: v),
        ),
      ),
      if (st.savedWifiProfiles.isNotEmpty) ...<SettingItem>[
        SettingSectionHeader(
          'net_sec_saved',
          s.tr(ru: 'Сохранённые сети Wi-Fi', en: 'Saved Wi-Fi', zh: '已保存的 Wi-Fi'),
        ),
        SettingInfoCardItem(
          id: 'net_saved_card',
          rows: st.savedWifiProfiles
              .map(
                (String ssid) => InfoRowData(
                  ssid,
                  ssid == st.wifiSsid
                      ? s.connected
                      : s.tr(ru: 'Сохранена', en: 'Saved', zh: '已保存'),
                ),
              )
              .toList(),
        ),
      ],
    ];
  }

  static List<SettingItem> _system(TvState st, S s, SettingsCallbacks cb) {
    final int remainMin = (st.sleepTimerSeconds / 60).ceil();
    final String? sleepSubtitle = st.sleepTimerSeconds > 0
        ? s.tr(
            ru: 'Осталось ~$remainMin мин',
            en: '~$remainMin min left',
            zh: '剩余约 $remainMin 分钟',
          )
        : null;

    return <SettingItem>[
      SettingSectionHeader(
        'sys_sec_power',
        s.tr(ru: 'Питание и время', en: 'Power & Time', zh: '电源与时间'),
        first: true,
      ),
      SettingSelectorItem(
        id: 'sys_sleep',
        title: s.tr(ru: 'Таймер сна', en: 'Sleep Timer', zh: '定时关机'),
        subtitle: sleepSubtitle,
        icon: TesseraIconId.timer,
        value: '${st.sleepTimerBucketMinutes}',
        options: <SelectorOption>[
          SelectorOption('0', s.sleepTimerLabel(0)),
          SelectorOption('10', s.sleepTimerLabel(10)),
          SelectorOption('20', s.sleepTimerLabel(20)),
          SelectorOption('30', s.sleepTimerLabel(30)),
          SelectorOption('60', s.sleepTimerLabel(60)),
          SelectorOption('90', s.sleepTimerLabel(90)),
          SelectorOption('120', s.sleepTimerLabel(120)),
          SelectorOption('180', s.sleepTimerLabel(180)),
          SelectorOption('240', s.sleepTimerLabel(240)),
        ],
        onChanged: (String v) => cb.setSleepTimer(int.tryParse(v) ?? 0),
      ),
      SettingToggleItem(
        id: 'sys_nosig',
        title: s.tr(
          ru: 'Выключение без сигнала',
          en: 'Auto Off (No Signal)',
          zh: '无信号自动关机',
        ),
        subtitle: s.tr(ru: 'Через 15 минут', en: 'After 15 minutes', zh: '15 分钟后'),
        icon: TesseraIconId.power,
        value: st.noSignalAutoOff,
        onChanged: (bool v) => cb.setSetting(
          'time',
          'noSignalAutoOff',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(noSignalAutoOff: v),
        ),
      ),
      SettingSelectorItem(
        id: 'sys_standby',
        title: s.tr(ru: 'Автоожидание', en: 'Automatic Standby', zh: '自动待机'),
        icon: TesseraIconId.clock,
        value: st.automaticStandBy,
        options: <SelectorOption>[
          SelectorOption('0', s.off),
          SelectorOption('2', s.tr(ru: '2 ч', en: '2h', zh: '2 小时')),
          SelectorOption('4', s.tr(ru: '4 ч', en: '4h', zh: '4 小时')),
          SelectorOption('6', s.tr(ru: '6 ч', en: '6h', zh: '6 小时')),
          SelectorOption('8', s.tr(ru: '8 ч', en: '8h', zh: '8 小时')),
        ],
        onChanged: (String v) => cb.setSetting(
          'time',
          'automaticStandBy',
          v,
          (TvState cur) => cur.copyWith(automaticStandBy: v),
        ),
      ),
      SettingToggleItem(
        id: 'sys_quickstart',
        title: s.tr(ru: 'Быстрый запуск+', en: 'Quick Start+', zh: '快速开机+'),
        icon: TesseraIconId.lightning,
        value: st.quickStartMode,
        onChanged: (bool v) => cb.setSetting(
          'option',
          'quickStartMode',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(quickStartMode: v),
        ),
      ),
      SettingToggleItem(
        id: 'sys_standbylight',
        title: s.tr(ru: 'Индикатор ожидания', en: 'Standby Light', zh: '待机指示灯'),
        icon: TesseraIconId.sunDim,
        value: st.standByLight,
        onChanged: (bool v) => cb.setSetting(
          'option',
          'standByLight',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(standByLight: v),
        ),
      ),
      SettingToggleItem(
        id: 'sys_autoclock',
        title: s.tr(ru: 'Автоматическое время', en: 'Automatic Time', zh: '自动时间'),
        icon: TesseraIconId.clock,
        value: st.autoClock,
        onChanged: (bool v) => cb.setSetting(
          'time',
          'autoClock',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(autoClock: v),
        ),
      ),
      SettingSectionHeader(
        'sys_sec_info',
        s.tr(ru: 'О телевизоре', en: 'About', zh: '关于电视'),
      ),
      SettingInfoCardItem(
        id: 'sys_info_card',
        rows: <InfoRowData>[
          InfoRowData(s.tr(ru: 'Модель', en: 'Model', zh: '型号'), st.modelName),
          InfoRowData('webOS', '25 (${st.webosRelease})'),
          InfoRowData(
            s.tr(ru: 'Прошивка', en: 'Firmware', zh: '固件版本'),
            st.firmwareVersion,
          ),
          InfoRowData(
            s.tr(ru: 'Наработка OLED', en: 'OLED Hours', zh: 'OLED 使用时长'),
            s.panelHoursLabel(st.panelUsageMinutes),
          ),
          InfoRowData('RAM', '${st.ramUsedMb} / ${st.ramTotalMb} MB'),
          InfoRowData(
            s.tr(ru: 'Аптайм', en: 'Uptime', zh: '运行时间'),
            st.uptimeText,
          ),
          InfoRowData(
            s.tr(ru: 'Серийный номер', en: 'Serial Number', zh: '序列号'),
            st.serialNumber,
          ),
        ],
      ),
      const SettingSpacerItem('sys_sp_reboot', height: 14),
      SettingActionItem(
        id: 'sys_reboot',
        title: s.tr(ru: 'Перезагрузить ТВ', en: 'Restart TV', zh: '重启电视'),
        icon: TesseraIconId.refresh,
        confirmPrompt: s.tr(
          ru: 'Перезагрузить телевизор?',
          en: 'Restart the TV?',
          zh: '确定重启电视吗？',
        ),
        destructive: true,
        onPressed: cb.rebootTv,
      ),
    ];
  }

  static List<SettingItem> _extra(
    TvState st,
    LocalPrefs prefs,
    S s,
    SettingsCallbacks cb,
  ) {
    return <SettingItem>[
      SettingSectionHeader(
        'ext_sec_ui',
        s.tr(ru: 'Интерфейс', en: 'Interface', zh: '界面'),
        first: true,
      ),
      SettingSelectorItem(
        id: 'ext_lang',
        title: s.tr(ru: 'Язык', en: 'Language', zh: '语言'),
        icon: TesseraIconId.globe,
        value: prefs.lang,
        options: AppLocale.values
            .map((AppLocale l) => SelectorOption(l.code, l.nativeName))
            .toList(),
        onChanged: cb.setLanguage,
      ),
      SettingSelectorItem(
        id: 'ext_accent',
        title: s.tr(ru: 'Цвет акцента', en: 'Accent Color', zh: '强调色'),
        icon: TesseraIconId.palette,
        value: prefs.accentId,
        options: SettingsTheme.accents
            .map(
              (AccentPreset a) => SelectorOption(
                a.id,
                a.label(s.locale),
                swatch: a.color,
              ),
            )
            .toList(),
        onChanged: cb.setAccent,
      ),
      SettingSectionHeader(
        'ext_sec_ads',
        s.tr(ru: 'Реклама LG', en: 'LG Promotions', zh: 'LG 推广内容'),
      ),
      SettingToggleItem(
        id: 'ext_home_promo',
        title: s.tr(
          ru: 'Промо на главном экране',
          en: 'Home Promotion',
          zh: '主屏幕推广',
        ),
        icon: TesseraIconId.megaphoneSlash,
        value: st.homePromotion,
        onChanged: (bool v) => cb.setSetting(
          'general',
          'homePromotion',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(homePromotion: v),
        ),
      ),
      SettingToggleItem(
        id: 'ext_ss_ad',
        title: s.tr(
          ru: 'Реклама на заставке',
          en: 'Screen Saver Ads',
          zh: '屏保广告',
        ),
        icon: TesseraIconId.megaphoneSlash,
        value: st.screenSaverAd,
        onChanged: (bool v) => cb.setSetting(
          'general',
          'screenSaverAd',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(screenSaverAd: v),
        ),
      ),
      SettingToggleItem(
        id: 'ext_live_promo',
        title: s.tr(ru: 'Промо Live Plus', en: 'Live Promotion', zh: '直播推广'),
        icon: TesseraIconId.megaphoneSlash,
        value: st.livePromotion,
        onChanged: (bool v) => cb.setSetting(
          'option',
          'livePromotion',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(livePromotion: v),
        ),
      ),
      SettingToggleItem(
        id: 'ext_custom_ad',
        title: s.tr(
          ru: 'Персонализация рекламы',
          en: 'Personalized Ads',
          zh: '个性化广告',
        ),
        icon: TesseraIconId.megaphoneSlash,
        value: st.customizedAd,
        onChanged: (bool v) => cb.setSetting(
          'general',
          'customizedAd',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(customizedAd: v),
        ),
      ),
      SettingSectionHeader(
        'ext_sec_a11y',
        s.tr(ru: 'Универсальный доступ', en: 'Accessibility', zh: '辅助功能'),
      ),
      SettingToggleItem(
        id: 'ext_highcontrast',
        title: s.tr(ru: 'Высокая контрастность', en: 'High Contrast', zh: '高对比度'),
        icon: TesseraIconId.contrast,
        value: st.highContrast,
        onChanged: (bool v) => cb.setSetting(
          'option',
          'highContrast',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(highContrast: v),
        ),
      ),
      SettingToggleItem(
        id: 'ext_audioguidance',
        title: s.tr(ru: 'Голосовые подсказки', en: 'Audio Guidance', zh: '语音引导'),
        icon: TesseraIconId.accessibility,
        value: st.audioGuidance,
        onChanged: (bool v) => cb.setSetting(
          'option',
          'audioGuidance',
          v ? 'on' : 'off',
          (TvState cur) => cur.copyWith(audioGuidance: v),
        ),
      ),
      SettingToggleItem(
        id: 'ext_grayscale',
        title: s.tr(ru: 'Оттенки серого', en: 'Grayscale', zh: '灰度模式'),
        icon: TesseraIconId.eye,
        value: st.grayscale,
        onChanged: (bool v) => cb.setAdjustments(grayscale: v),
      ),
      SettingToggleItem(
        id: 'ext_invert',
        title: s.tr(ru: 'Инверсия цветов', en: 'Invert Colors', zh: '颜色反转'),
        icon: TesseraIconId.contrast,
        value: st.colorInversion,
        onChanged: (bool v) => cb.setAdjustments(colorInversion: v),
      ),
    ];
  }
}
