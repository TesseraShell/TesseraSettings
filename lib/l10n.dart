enum AppLocale {
  en(code: 'en', nativeName: 'English'),
  ru(code: 'ru', nativeName: 'Русский'),
  zh(code: 'zh', nativeName: '简体中文');

  const AppLocale({required this.code, required this.nativeName});

  final String code;
  final String nativeName;

  static AppLocale fromCode(String? code) {
    for (final AppLocale loc in AppLocale.values) {
      if (loc.code == code) return loc;
    }
    return AppLocale.en;
  }
}

class S {
  const S(this.locale);

  factory S.fromCode(String? code) => S(AppLocale.fromCode(code));

  final AppLocale locale;

  bool get isRu => locale == AppLocale.ru;

  String tr({
    required String ru,
    required String en,
    required String zh,
  }) {
    switch (locale) {
      case AppLocale.en:
        return en;
      case AppLocale.ru:
        return ru;
      case AppLocale.zh:
        return zh;
    }
  }

  String get appTitle => tr(
        ru: 'Системные настройки',
        en: 'System Settings',
        zh: '系统设置',
      );
  String get on => tr(ru: 'Вкл', en: 'On', zh: '开');
  String get off => tr(ru: 'Выкл', en: 'Off', zh: '关');
  String get confirm => tr(ru: 'Подтвердить', en: 'Confirm', zh: '确认');
  String get cancel => tr(ru: 'Отмена', en: 'Cancel', zh: '取消');
  String get refresh => tr(ru: 'Обновить', en: 'Refresh', zh: '刷新');
  String get close => tr(ru: 'Закрыть', en: 'Close', zh: '关闭');
  String get screenOffQuick =>
      tr(ru: 'Выключить экран', en: 'Display Off', zh: '关闭屏幕');
  String get connected => tr(ru: 'Подключено', en: 'Connected', zh: '已连接');
  String get disconnected =>
      tr(ru: 'Не подключено', en: 'Not Connected', zh: '未连接');
  String get connect => tr(ru: 'Подключить', en: 'Connect', zh: '连接');
  String get disconnect => tr(ru: 'Отключить', en: 'Disconnect', zh: '断开');
  String get switchTo => tr(ru: 'Открыть', en: 'Open', zh: '切换');

  String get catPicture => tr(ru: 'Изображение', en: 'Picture', zh: '图像');
  String get catGame => tr(ru: 'Игры', en: 'Gaming', zh: '游戏');
  String get catSound => tr(ru: 'Звук', en: 'Sound', zh: '声音');
  String get catOled => 'OLED';
  String get catHdmi => tr(ru: 'Входы HDMI', en: 'HDMI Inputs', zh: 'HDMI 输入');
  String get catNetwork => tr(ru: 'Сеть', en: 'Network', zh: '网络');
  String get catSystem => tr(ru: 'Система', en: 'System', zh: '系统');
  String get catExtra => tr(ru: 'Дополнительно', en: 'More', zh: '更多');

  String pictureModeLabel(String v) {
    switch (v) {
      case 'vivid':
      case 'hdrVivid':
      case 'dolbyHdrVivid':
        return tr(ru: 'Яркий', en: 'Vivid', zh: '鲜艳');
      case 'normal':
      case 'hdrStandard':
      case 'dolbyHdrStandard':
        return tr(ru: 'Стандартный', en: 'Standard', zh: '标准');
      case 'eco':
      case 'hdrEco':
      case 'aps':
        return 'APS';
      case 'cinema':
      case 'hdrCinema':
      case 'dolbyHdrCinema':
        return tr(ru: 'Кино', en: 'Cinema', zh: '影院');
      case 'hdrCinemaBright':
      case 'dolbyHdrCinemaBright':
        return tr(ru: 'Кино (дом)', en: 'Cinema Home', zh: '影院回家');
      case 'dolbyHdrDark':
        return tr(ru: 'Кино (тёмн.)', en: 'Cinema Dark', zh: '暗室影院');
      case 'sports':
      case 'hdrSports':
        return tr(ru: 'Спорт', en: 'Sports', zh: '体育');
      case 'game':
      case 'hdrGame':
      case 'dolbyHdrGame':
        return tr(ru: 'Оптимизатор игр', en: 'Game Optimizer', zh: '游戏优化器');
      case 'filmMaker':
      case 'hdrFilmMakerMode':
      case 'dolbyHdrFilmMakerMode':
        return 'FILMMAKER MODE';
      case 'expert1':
        return tr(ru: 'Эксперт (светло)', en: 'ISF Bright', zh: 'ISF 专家（明亮）');
      case 'expert2':
        return tr(ru: 'Эксперт (темно)', en: 'ISF Dark', zh: 'ISF 专家（暗室）');
      case 'personalized':
      case 'hdrPersonalized':
      case 'dolbyHdrPersonalized':
        return tr(ru: 'Персональный', en: 'Personalized', zh: '个性化');
      default:
        return v;
    }
  }

  String soundOutputLabel(String v) {
    switch (v) {
      case 'tv_speaker':
        return tr(ru: 'Динамик ТВ', en: 'TV Speaker', zh: '电视扬声器');
      case 'external_arc':
        return 'HDMI (eARC)';
      case 'external_optical':
        return tr(ru: 'Оптика', en: 'Optical', zh: '光纤');
      case 'bt_soundbar':
      case 'bt_audio':
        return 'Bluetooth';
      case 'tv_speaker_external_arc':
        return tr(ru: 'ТВ + HDMI ARC', en: 'TV + HDMI ARC', zh: '电视 + HDMI ARC');
      case 'tv_speaker_optical_arc':
        return tr(ru: 'ТВ + Оптика', en: 'TV + Optical', zh: '电视 + 光纤');
      case 'tv_speaker_bluetooth':
        return tr(ru: 'ТВ + Bluetooth', en: 'TV + Bluetooth', zh: '电视 + 蓝牙');
      case 'headphone':
        return tr(ru: 'Наушники', en: 'Headphones', zh: '有线耳机');
      case 'lineout':
        return tr(ru: 'Линейный выход', en: 'Line Out', zh: '音频线性输出');
      case 'wisa_speaker':
        return 'WiSA';
      case 'usb_speaker':
        return 'USB Audio';
      default:
        return v;
    }
  }

  String soundModeLabel(String v) {
    switch (v) {
      case 'standard':
        return tr(ru: 'Стандартный', en: 'Standard', zh: '标准');
      case 'movie':
        return tr(ru: 'Кино', en: 'Cinema', zh: '影院');
      case 'music':
        return tr(ru: 'Музыка', en: 'Music', zh: '音乐');
      case 'sports':
        return tr(ru: 'Спорт', en: 'Sports', zh: '体育');
      case 'news':
        return tr(ru: 'Голос', en: 'Voice', zh: '人声');
      case 'game':
        return tr(ru: 'Игровой', en: 'Game Optimizer', zh: '游戏优化器');
      case 'aiSoundPlus':
        return 'AI Sound Pro';
      case 'personalized':
        return tr(ru: 'Персональный', en: 'Personalized', zh: '个性化');
      default:
        return v;
    }
  }

  String levelLabel(String v) {
    switch (v) {
      case 'off':
        return off;
      case 'auto':
        return tr(ru: 'Авто', en: 'Auto', zh: '自动');
      case 'min':
      case 'low':
      case 'light':
      case 'level1':
        return tr(ru: 'Низкий', en: 'Low', zh: '低');
      case 'med':
      case 'medium':
      case 'level2':
        return tr(ru: 'Средний', en: 'Medium', zh: '中');
      case 'max':
      case 'high':
      case 'strong':
      case 'level3':
        return tr(ru: 'Высокий', en: 'High', zh: '高');
      default:
        return v;
    }
  }

  String truMotionLabel(String v) {
    switch (v) {
      case 'off':
        return off;
      case 'cinemaClear':
        return tr(ru: 'Кинематограф.', en: 'Cinematic', zh: '电影动态');
      case 'natural':
        return tr(ru: 'Естественно', en: 'Natural', zh: '自然');
      case 'smooth':
        return tr(ru: 'Плавно', en: 'Smooth', zh: '流畅');
      case 'user':
        return tr(ru: 'Пользователь', en: 'User', zh: '自定义');
      default:
        return v;
    }
  }

  String aspectRatioLabel(String v) {
    switch (v) {
      case '16x9':
        return '16:9';
      case 'just_scan':
        return tr(ru: 'Исходный 1:1', en: 'Original 1:1', zh: '点对点 1:1');
      case 'original':
        return tr(ru: 'Оригинал', en: 'Original', zh: '原始比例');
      case 'full_wide':
        return tr(ru: 'Во весь экран', en: 'Full Screen', zh: '全屏');
      case '4x3':
        return '4:3';
      case '14x9':
        return '14:9';
      case 'zoom':
        return tr(ru: 'Увеличение', en: 'Zoom', zh: '缩放');
      case 'cinema_zoom':
        return tr(ru: 'Киноувеличение', en: 'Cinema Zoom', zh: '影院缩放');
      default:
        return v;
    }
  }

  String colorTempLabel(int v) {
    if (v == 0) return '0';
    if (v < 0) return tr(ru: 'Тёпл. ${-v}', en: 'Warm ${-v}', zh: '暖色 ${-v}');
    return tr(ru: 'Холод. $v', en: 'Cool $v', zh: '冷色 $v');
  }

  String signedIntLabel(int v) {
    if (v == 0) return '0';
    return v > 0 ? '+$v' : '$v';
  }

  String sleepTimerLabel(int minutes) {
    if (minutes <= 0) return off;
    if (minutes < 60) {
      return tr(ru: '$minutes мин', en: '$minutes min', zh: '$minutes 分钟');
    }
    final int h = minutes ~/ 60;
    final int m = minutes % 60;
    if (m == 0) return tr(ru: '$h ч', en: '${h}h', zh: '$h 小时');
    return tr(ru: '$h ч $m мин', en: '${h}h ${m}m', zh: '$h 小时 $m 分');
  }

  String panelHoursLabel(int totalMinutes) {
    if (totalMinutes <= 0) return '—';
    final int h = totalMinutes ~/ 60;
    final int m = totalMinutes % 60;
    if (h == 0) return tr(ru: '$m мин', en: '$m min', zh: '$m 分钟');
    return tr(ru: '$h ч $m мин', en: '${h}h ${m}m', zh: '$h 小时 $m 分');
  }
}
