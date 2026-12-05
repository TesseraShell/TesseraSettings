class TvState {
  const TvState({
    this.loaded = false,
    this.foregroundAppId = '',
    this.dynamicRange = 'sdr',
    this.activeInput = 'default',
    this.pictureMode = 'filmMaker',
    this.backlight = 80,
    this.contrast = 85,
    this.brightness = 50,
    this.sharpness = 10,
    this.color = 50,
    this.tint = 0,
    this.colorTemperature = -40,
    this.peakBrightness = 'off',
    this.hdrDynamicToneMapping = 'on',
    this.colorGamut = 'auto',
    this.truMotionMode = 'off',
    this.truMotionJudder = 0,
    this.truMotionBlur = 10,
    this.realCinema = true,
    this.motionProOLED = 'off',
    this.smoothGradation = 'off',
    this.noiseReduction = 'off',
    this.mpegNoiseReduction = 'off',
    this.filmMakerModeAuto = true,
    this.aspectRatio = '16x9',
    this.energySaving = 'off',
    this.eyeComfortMode = false,
    this.gameOptimization = true,
    this.gameGenre = 'Standard',
    this.blackStabilizer = 10,
    this.whiteStabilizer = 10,
    this.lowLevelAdjustment = 0,
    this.inputOptimization = 'auto',
    this.freesync = false,
    this.enable144HzBooster = false,
    this.enableALLM = true,
    this.qmsVrr = true,
    this.enableDolbyVisionPC = false,
    this.darkMode = 'off',
    this.blueLight = 'off',
    this.gameScreenRatio = '16:9',
    this.gameScreenPosition = 'middle',
    this.aiGameSound = true,
    this.vrrByPort = const <String, bool>{
      'hdmi1': false,
      'hdmi2': true,
      'hdmi3': false,
      'hdmi4': false,
    },
    this.volume = 15,
    this.muted = false,
    this.soundOutput = 'tv_speaker',
    this.soundMode = 'standard',
    this.supportAtmos = true,
    this.eArcSupport = true,
    this.soundOutputDigital = 'auto',
    this.avSyncBypass = false,
    this.audioBalance = 0,
    this.autoVolume = false,
    this.clearVoice = 'off',
    this.tvSetupConfiguration = 'stand',
    this.tvPowerSound = true,
    this.btDevices = const <BtAudioDevice>[],
    this.screenShift = true,
    this.logoLuminanceAdjust = 'strong',
    this.scheduledPixelCleaning = false,
    this.oledCareMode = 'off',
    this.panelUsageMinutes = 0,
    this.hdmiPorts = const <HdmiPortState>[],
    this.simplinkEnable = true,
    this.simplinkAutoPowerOn = true,
    this.pointerSpeed = 'normal',
    this.pointerSize = 'medium',
    this.networkType = 'wifi',
    this.networkConnected = false,
    this.wifiSsid = '',
    this.wifiFreqMhz = '',
    this.wifiChannel = '',
    this.ipAddress = '—',
    this.gateway = '—',
    this.dns = '—',
    this.ipv6Address = '',
    this.deviceName = 'LG webOS TV',
    this.wolEnabled = true,
    this.allowMobileAccess = true,
    this.ipv6Enabled = true,
    this.savedWifiProfiles = const <String>[],
    this.sleepTimerSeconds = 0,
    this.noSignalAutoOff = true,
    this.automaticStandBy = '8',
    this.quickStartMode = false,
    this.standByLight = false,
    this.logoLight = 'off',
    this.autoClock = true,
    this.modelName = 'LG webOS TV',
    this.firmwareVersion = '—',
    this.webosRelease = '10.x',
    this.serialNumber = '—',
    this.ramUsedMb = 0,
    this.ramTotalMb = 2048,
    this.uptimeText = '—',
    this.highContrast = false,
    this.audioGuidance = false,
    this.grayscale = false,
    this.colorInversion = false,
    this.homePromotion = false,
    this.screenSaverAd = false,
    this.livePromotion = false,
    this.customizedAd = false,
  });

  final bool loaded;

  final String foregroundAppId;
  final String dynamicRange;
  final String activeInput;

  final String pictureMode;
  final int backlight;
  final int contrast;
  final int brightness;
  final int sharpness;
  final int color;
  final int tint;
  final int colorTemperature;
  final String peakBrightness;
  final String hdrDynamicToneMapping;
  final String colorGamut;
  final String truMotionMode;
  final int truMotionJudder;
  final int truMotionBlur;
  final bool realCinema;
  final String motionProOLED;
  final String smoothGradation;
  final String noiseReduction;
  final String mpegNoiseReduction;
  final bool filmMakerModeAuto;
  final String aspectRatio;
  final String energySaving;
  final bool eyeComfortMode;

  final bool gameOptimization;
  final String gameGenre;
  final int blackStabilizer;
  final int whiteStabilizer;
  final int lowLevelAdjustment;
  final String inputOptimization;
  final bool freesync;
  final bool enable144HzBooster;
  final bool enableALLM;
  final bool qmsVrr;
  final bool enableDolbyVisionPC;
  final String darkMode;
  final String blueLight;
  final String gameScreenRatio;
  final String gameScreenPosition;
  final bool aiGameSound;
  final Map<String, bool> vrrByPort;

  final int volume;
  final bool muted;
  final String soundOutput;
  final String soundMode;
  final bool supportAtmos;
  final bool eArcSupport;
  final String soundOutputDigital;
  final bool avSyncBypass;
  final int audioBalance;
  final bool autoVolume;
  final String clearVoice;
  final String tvSetupConfiguration;
  final bool tvPowerSound;
  final List<BtAudioDevice> btDevices;

  final bool screenShift;
  final String logoLuminanceAdjust;
  final bool scheduledPixelCleaning;
  final String oledCareMode;
  final int panelUsageMinutes;

  final List<HdmiPortState> hdmiPorts;
  final bool simplinkEnable;
  final bool simplinkAutoPowerOn;
  final String pointerSpeed;
  final String pointerSize;

  final String networkType;
  final bool networkConnected;
  final String wifiSsid;
  final String wifiFreqMhz;
  final String wifiChannel;
  final String ipAddress;
  final String gateway;
  final String dns;
  final String ipv6Address;
  final String deviceName;
  final bool wolEnabled;
  final bool allowMobileAccess;
  final bool ipv6Enabled;
  final List<String> savedWifiProfiles;

  final int sleepTimerSeconds;
  final bool noSignalAutoOff;
  final String automaticStandBy;
  final bool quickStartMode;
  final bool standByLight;
  final String logoLight;
  final bool autoClock;
  final String modelName;
  final String firmwareVersion;
  final String webosRelease;
  final String serialNumber;
  final int ramUsedMb;
  final int ramTotalMb;
  final String uptimeText;

  final bool highContrast;
  final bool audioGuidance;
  final bool grayscale;
  final bool colorInversion;
  final bool homePromotion;
  final bool screenSaverAd;
  final bool livePromotion;
  final bool customizedAd;

  String get dynamicRangeBadge {
    switch (dynamicRange) {
      case 'dolbyHdr':
        return 'Dolby Vision';
      case 'hdr':
        return 'HDR';
      default:
        return 'SDR';
    }
  }

  String get activeHdmiKey {
    final String lower = foregroundAppId.toLowerCase();
    for (int i = 1; i <= 4; i++) {
      if (lower.endsWith('hdmi$i')) return 'hdmi$i';
    }
    if (activeInput.toLowerCase().startsWith('hdmi')) {
      return activeInput.toLowerCase();
    }
    return '';
  }

  String get formattedPanelHours {
    if (panelUsageMinutes <= 0) return '—';
    final int hours = panelUsageMinutes ~/ 60;
    final int mins = panelUsageMinutes % 60;
    return '${hours}h ${mins}m';
  }

  String get formattedPanelHoursEn {
    if (panelUsageMinutes <= 0) return '—';
    final int hours = panelUsageMinutes ~/ 60;
    final int mins = panelUsageMinutes % 60;
    return '${hours}h ${mins}m';
  }

  int get sleepTimerBucketMinutes {
    if (sleepTimerSeconds <= 0) return 0;
    final int mins = (sleepTimerSeconds / 60).ceil();
    const List<int> buckets = <int>[10, 20, 30, 60, 90, 120, 180, 240];
    for (final int b in buckets) {
      if (mins <= b) return b;
    }
    return 240;
  }

  TvState copyWith({
    bool? loaded,
    String? foregroundAppId,
    String? dynamicRange,
    String? activeInput,
    String? pictureMode,
    int? backlight,
    int? contrast,
    int? brightness,
    int? sharpness,
    int? color,
    int? tint,
    int? colorTemperature,
    String? peakBrightness,
    String? hdrDynamicToneMapping,
    String? colorGamut,
    String? truMotionMode,
    int? truMotionJudder,
    int? truMotionBlur,
    bool? realCinema,
    String? motionProOLED,
    String? smoothGradation,
    String? noiseReduction,
    String? mpegNoiseReduction,
    bool? filmMakerModeAuto,
    String? aspectRatio,
    String? energySaving,
    bool? eyeComfortMode,
    bool? gameOptimization,
    String? gameGenre,
    int? blackStabilizer,
    int? whiteStabilizer,
    int? lowLevelAdjustment,
    String? inputOptimization,
    bool? freesync,
    bool? enable144HzBooster,
    bool? enableALLM,
    bool? qmsVrr,
    bool? enableDolbyVisionPC,
    String? darkMode,
    String? blueLight,
    String? gameScreenRatio,
    String? gameScreenPosition,
    bool? aiGameSound,
    Map<String, bool>? vrrByPort,
    int? volume,
    bool? muted,
    String? soundOutput,
    String? soundMode,
    bool? supportAtmos,
    bool? eArcSupport,
    String? soundOutputDigital,
    bool? avSyncBypass,
    int? audioBalance,
    bool? autoVolume,
    String? clearVoice,
    String? tvSetupConfiguration,
    bool? tvPowerSound,
    List<BtAudioDevice>? btDevices,
    bool? screenShift,
    String? logoLuminanceAdjust,
    bool? scheduledPixelCleaning,
    String? oledCareMode,
    int? panelUsageMinutes,
    List<HdmiPortState>? hdmiPorts,
    bool? simplinkEnable,
    bool? simplinkAutoPowerOn,
    String? pointerSpeed,
    String? pointerSize,
    String? networkType,
    bool? networkConnected,
    String? wifiSsid,
    String? wifiFreqMhz,
    String? wifiChannel,
    String? ipAddress,
    String? gateway,
    String? dns,
    String? ipv6Address,
    String? deviceName,
    bool? wolEnabled,
    bool? allowMobileAccess,
    bool? ipv6Enabled,
    List<String>? savedWifiProfiles,
    int? sleepTimerSeconds,
    bool? noSignalAutoOff,
    String? automaticStandBy,
    bool? quickStartMode,
    bool? standByLight,
    String? logoLight,
    bool? autoClock,
    String? modelName,
    String? firmwareVersion,
    String? webosRelease,
    String? serialNumber,
    int? ramUsedMb,
    int? ramTotalMb,
    String? uptimeText,
    bool? highContrast,
    bool? audioGuidance,
    bool? grayscale,
    bool? colorInversion,
    bool? homePromotion,
    bool? screenSaverAd,
    bool? livePromotion,
    bool? customizedAd,
  }) {
    return TvState(
      loaded: loaded ?? this.loaded,
      foregroundAppId: foregroundAppId ?? this.foregroundAppId,
      dynamicRange: dynamicRange ?? this.dynamicRange,
      activeInput: activeInput ?? this.activeInput,
      pictureMode: pictureMode ?? this.pictureMode,
      backlight: backlight ?? this.backlight,
      contrast: contrast ?? this.contrast,
      brightness: brightness ?? this.brightness,
      sharpness: sharpness ?? this.sharpness,
      color: color ?? this.color,
      tint: tint ?? this.tint,
      colorTemperature: colorTemperature ?? this.colorTemperature,
      peakBrightness: peakBrightness ?? this.peakBrightness,
      hdrDynamicToneMapping:
          hdrDynamicToneMapping ?? this.hdrDynamicToneMapping,
      colorGamut: colorGamut ?? this.colorGamut,
      truMotionMode: truMotionMode ?? this.truMotionMode,
      truMotionJudder: truMotionJudder ?? this.truMotionJudder,
      truMotionBlur: truMotionBlur ?? this.truMotionBlur,
      realCinema: realCinema ?? this.realCinema,
      motionProOLED: motionProOLED ?? this.motionProOLED,
      smoothGradation: smoothGradation ?? this.smoothGradation,
      noiseReduction: noiseReduction ?? this.noiseReduction,
      mpegNoiseReduction: mpegNoiseReduction ?? this.mpegNoiseReduction,
      filmMakerModeAuto: filmMakerModeAuto ?? this.filmMakerModeAuto,
      aspectRatio: aspectRatio ?? this.aspectRatio,
      energySaving: energySaving ?? this.energySaving,
      eyeComfortMode: eyeComfortMode ?? this.eyeComfortMode,
      gameOptimization: gameOptimization ?? this.gameOptimization,
      gameGenre: gameGenre ?? this.gameGenre,
      blackStabilizer: blackStabilizer ?? this.blackStabilizer,
      whiteStabilizer: whiteStabilizer ?? this.whiteStabilizer,
      lowLevelAdjustment: lowLevelAdjustment ?? this.lowLevelAdjustment,
      inputOptimization: inputOptimization ?? this.inputOptimization,
      freesync: freesync ?? this.freesync,
      enable144HzBooster: enable144HzBooster ?? this.enable144HzBooster,
      enableALLM: enableALLM ?? this.enableALLM,
      qmsVrr: qmsVrr ?? this.qmsVrr,
      enableDolbyVisionPC: enableDolbyVisionPC ?? this.enableDolbyVisionPC,
      darkMode: darkMode ?? this.darkMode,
      blueLight: blueLight ?? this.blueLight,
      gameScreenRatio: gameScreenRatio ?? this.gameScreenRatio,
      gameScreenPosition: gameScreenPosition ?? this.gameScreenPosition,
      aiGameSound: aiGameSound ?? this.aiGameSound,
      vrrByPort: vrrByPort ?? this.vrrByPort,
      volume: volume ?? this.volume,
      muted: muted ?? this.muted,
      soundOutput: soundOutput ?? this.soundOutput,
      soundMode: soundMode ?? this.soundMode,
      supportAtmos: supportAtmos ?? this.supportAtmos,
      eArcSupport: eArcSupport ?? this.eArcSupport,
      soundOutputDigital: soundOutputDigital ?? this.soundOutputDigital,
      avSyncBypass: avSyncBypass ?? this.avSyncBypass,
      audioBalance: audioBalance ?? this.audioBalance,
      autoVolume: autoVolume ?? this.autoVolume,
      clearVoice: clearVoice ?? this.clearVoice,
      tvSetupConfiguration: tvSetupConfiguration ?? this.tvSetupConfiguration,
      tvPowerSound: tvPowerSound ?? this.tvPowerSound,
      btDevices: btDevices ?? this.btDevices,
      screenShift: screenShift ?? this.screenShift,
      logoLuminanceAdjust: logoLuminanceAdjust ?? this.logoLuminanceAdjust,
      scheduledPixelCleaning:
          scheduledPixelCleaning ?? this.scheduledPixelCleaning,
      oledCareMode: oledCareMode ?? this.oledCareMode,
      panelUsageMinutes: panelUsageMinutes ?? this.panelUsageMinutes,
      hdmiPorts: hdmiPorts ?? this.hdmiPorts,
      simplinkEnable: simplinkEnable ?? this.simplinkEnable,
      simplinkAutoPowerOn: simplinkAutoPowerOn ?? this.simplinkAutoPowerOn,
      pointerSpeed: pointerSpeed ?? this.pointerSpeed,
      pointerSize: pointerSize ?? this.pointerSize,
      networkType: networkType ?? this.networkType,
      networkConnected: networkConnected ?? this.networkConnected,
      wifiSsid: wifiSsid ?? this.wifiSsid,
      wifiFreqMhz: wifiFreqMhz ?? this.wifiFreqMhz,
      wifiChannel: wifiChannel ?? this.wifiChannel,
      ipAddress: ipAddress ?? this.ipAddress,
      gateway: gateway ?? this.gateway,
      dns: dns ?? this.dns,
      ipv6Address: ipv6Address ?? this.ipv6Address,
      deviceName: deviceName ?? this.deviceName,
      wolEnabled: wolEnabled ?? this.wolEnabled,
      allowMobileAccess: allowMobileAccess ?? this.allowMobileAccess,
      ipv6Enabled: ipv6Enabled ?? this.ipv6Enabled,
      savedWifiProfiles: savedWifiProfiles ?? this.savedWifiProfiles,
      sleepTimerSeconds: sleepTimerSeconds ?? this.sleepTimerSeconds,
      noSignalAutoOff: noSignalAutoOff ?? this.noSignalAutoOff,
      automaticStandBy: automaticStandBy ?? this.automaticStandBy,
      quickStartMode: quickStartMode ?? this.quickStartMode,
      standByLight: standByLight ?? this.standByLight,
      logoLight: logoLight ?? this.logoLight,
      autoClock: autoClock ?? this.autoClock,
      modelName: modelName ?? this.modelName,
      firmwareVersion: firmwareVersion ?? this.firmwareVersion,
      webosRelease: webosRelease ?? this.webosRelease,
      serialNumber: serialNumber ?? this.serialNumber,
      ramUsedMb: ramUsedMb ?? this.ramUsedMb,
      ramTotalMb: ramTotalMb ?? this.ramTotalMb,
      uptimeText: uptimeText ?? this.uptimeText,
      highContrast: highContrast ?? this.highContrast,
      audioGuidance: audioGuidance ?? this.audioGuidance,
      grayscale: grayscale ?? this.grayscale,
      colorInversion: colorInversion ?? this.colorInversion,
      homePromotion: homePromotion ?? this.homePromotion,
      screenSaverAd: screenSaverAd ?? this.screenSaverAd,
      livePromotion: livePromotion ?? this.livePromotion,
      customizedAd: customizedAd ?? this.customizedAd,
    );
  }
}

class HdmiPortState {
  const HdmiPortState({
    required this.portNumber,
    required this.appId,
    required this.label,
    required this.connected,
    required this.detectedDevice,
    required this.deepColor,
    required this.passThrough444,
    required this.vrrEnabled,
    required this.freesyncOled,
  });

  final int portNumber;
  final String appId;
  final String label;
  final bool connected;
  final String detectedDevice;
  final String deepColor;
  final bool passThrough444;
  final bool vrrEnabled;
  final bool freesyncOled;

  String get portKey => 'hdmi$portNumber';
  String get upperKey => 'HDMI$portNumber';

  HdmiPortState copyWith({
    String? deepColor,
    bool? passThrough444,
    bool? vrrEnabled,
    bool? freesyncOled,
  }) {
    return HdmiPortState(
      portNumber: portNumber,
      appId: appId,
      label: label,
      connected: connected,
      detectedDevice: detectedDevice,
      deepColor: deepColor ?? this.deepColor,
      passThrough444: passThrough444 ?? this.passThrough444,
      vrrEnabled: vrrEnabled ?? this.vrrEnabled,
      freesyncOled: freesyncOled ?? this.freesyncOled,
    );
  }
}

class BtAudioDevice {
  const BtAudioDevice({
    required this.address,
    required this.name,
    required this.connected,
  });

  final String address;
  final String name;
  final bool connected;
}
