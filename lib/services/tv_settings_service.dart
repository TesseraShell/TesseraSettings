import 'dart:async';
import 'dart:io';

import '../models/tv_state.dart';
import 'luna.dart';

class TvSettingsService {
  TvSettingsService._();

  static const String _settingsGet =
      'luna://com.webos.settingsservice/getSystemSettings';
  static const String _settingsSet =
      'luna://com.webos.settingsservice/setSystemSettings';

  static Future<TvState> fetchAll() async {
    if (!Luna.isWebOs) {
      return _mockState();
    }

    final List<Map<String, Object?>?> results = await Future.wait<
        Map<String, Object?>?>(<Future<Map<String, Object?>?>>[
      Luna.call(_settingsGet, const <String, Object?>{'category': 'picture'}),
      Luna.call(_settingsGet, const <String, Object?>{'category': 'sound'}),
      Luna.call(_settingsGet, const <String, Object?>{'category': 'other'}),
      Luna.call(_settingsGet, const <String, Object?>{'category': 'option'}),
      Luna.call(_settingsGet, const <String, Object?>{'category': 'general'}),
      Luna.call(_settingsGet, const <String, Object?>{'category': 'network'}),
      Luna.call(_settingsGet, const <String, Object?>{'category': 'time'}),
      Luna.call(
        'luna://com.webos.service.audio/master/getVolume',
        const <String, Object?>{},
      ),
      Luna.call(
        'luna://com.webos.service.eim/getAllInputStatus',
        const <String, Object?>{},
      ),
      Luna.call(
        'luna://com.webos.service.connectionmanager/getStatus',
        const <String, Object?>{},
      ),
      Luna.call(
        'luna://com.webos.service.panelcontroller/getPanelUsageTime',
        const <String, Object?>{'subscribe': false},
      ),
      Luna.call(
        'luna://com.webos.service.tvReservationAgent/timer/sleep/getRemainTime',
        const <String, Object?>{},
      ),
      Luna.call(
        'luna://com.webos.service.tv.systemproperty/getSystemInfo',
        const <String, Object?>{
          'keys': <String>[
            'modelName',
            'firmwareVersion',
            'sdkVersion',
            'serialNumber',
          ],
        },
      ),
      Luna.call(
        'luna://com.webos.service.btaudiosrc/getPairedDevices',
        const <String, Object?>{},
      ),
      Luna.call(
        'luna://com.webos.applicationManager/getForegroundAppInfo',
        const <String, Object?>{},
      ),
      Luna.call(
        'luna://com.webos.service.wifi/getprofilelist',
        const <String, Object?>{},
      ),
    ]);

    final Map<String, Object?> picResp = results[0] ?? const <String, Object?>{};
    final Map<String, Object?> sndResp = results[1] ?? const <String, Object?>{};
    final Map<String, Object?> othResp = results[2] ?? const <String, Object?>{};
    final Map<String, Object?> optResp = results[3] ?? const <String, Object?>{};
    final Map<String, Object?> genResp = results[4] ?? const <String, Object?>{};
    final Map<String, Object?> netResp = results[5] ?? const <String, Object?>{};
    final Map<String, Object?> timResp = results[6] ?? const <String, Object?>{};
    final Map<String, Object?> volResp = results[7] ?? const <String, Object?>{};
    final Map<String, Object?> eimResp = results[8] ?? const <String, Object?>{};
    final Map<String, Object?> conResp = results[9] ?? const <String, Object?>{};
    final Map<String, Object?> pnlResp = results[10] ?? const <String, Object?>{};
    final Map<String, Object?> slpResp = results[11] ?? const <String, Object?>{};
    final Map<String, Object?> sysResp = results[12] ?? const <String, Object?>{};
    final Map<String, Object?> btResp = results[13] ?? const <String, Object?>{};
    final Map<String, Object?> fgResp = results[14] ?? const <String, Object?>{};
    final Map<String, Object?> profResp = results[15] ?? const <String, Object?>{};

    final Map<String, Object?> pic = _asMap(picResp['settings']);
    final Map<String, Object?> picDim = _asMap(picResp['dimension']);
    final Map<String, Object?> snd = _asMap(sndResp['settings']);
    final Map<String, Object?> oth = _asMap(othResp['settings']);
    final Map<String, Object?> opt = _asMap(optResp['settings']);
    final Map<String, Object?> gen = _asMap(genResp['settings']);
    final Map<String, Object?> net = _asMap(netResp['settings']);
    final Map<String, Object?> tim = _asMap(timResp['settings']);

    final Map<String, Object?> volStatus = _asMap(volResp['volumeStatus']);
    final int volume = _asInt(volStatus['volume'], 15);
    final bool muted = volStatus['muteStatus'] == true;

    final Map<String, Object?> gameModeMap = _asMap(oth['gameMode']);
    final Map<String, bool> vrrByPort = <String, bool>{
      for (int i = 1; i <= 4; i++)
        'hdmi$i': _asOnOff(gameModeMap['hdmi$i'], false),
    };

    final Map<String, Map<String, Object?>> eimById =
        <String, Map<String, Object?>>{};
    final Object? eimDevices = eimResp['devices'];
    if (eimDevices is List<Object?>) {
      for (final Object? entry in eimDevices) {
        if (entry is Map<String, Object?>) {
          final String id = _asStr(entry['id'], '');
          if (id.isNotEmpty) eimById[id] = entry;
        }
      }
    }

    final List<HdmiPortState> hdmiPorts = <HdmiPortState>[];
    for (int i = 1; i <= 4; i++) {
      final Map<String, Object?> dev =
          eimById['HDMI_$i'] ?? const <String, Object?>{};
      final String rawAuto = _asStr(oth['uhdDeepColorAutoStatusHDMI$i'], '');
      final String cleanedDevice = (rawAuto == 'unknown' || rawAuto == 'none')
          ? ''
          : rawAuto.replaceAll('_', ' ');
      final String rawDeep8k = _asStr(oth['uhdDeepColor8kHDMI$i'], '');
      final String rawDeep4k = _asStr(oth['uhdDeepColorHDMI$i'], 'off');
      final String deepColor = rawDeep8k.isNotEmpty
          ? rawDeep8k
          : (rawDeep4k == 'on' ? '4k' : 'off');
      final String rawLabel = _asStr(dev['label'], '').trim();
      hdmiPorts.add(
        HdmiPortState(
          portNumber: i,
          appId: _asStr(dev['appId'], 'com.webos.app.hdmi$i'),
          label: rawLabel.isNotEmpty ? rawLabel : 'HDMI $i',
          connected: dev['connected'] == true,
          detectedDevice: cleanedDevice,
          deepColor: deepColor,
          passThrough444: _asOnOff(oth['444BypassHDMI$i'], false),
          vrrEnabled: vrrByPort['hdmi$i'] ?? false,
          freesyncOled: _asOnOff(oth['freesyncOLEDHDMI$i'], false),
        ),
      );
    }

    final List<BtAudioDevice> btDevices = <BtAudioDevice>[];
    final Object? rawBtList = btResp['devices'];
    if (rawBtList is List<Object?>) {
      for (final Object? item in rawBtList) {
        if (item is Map<String, Object?>) {
          final String addr = _asStr(item['address'], '');
          final String name = _asStr(item['name'], addr);
          if (addr.isNotEmpty) {
            btDevices.add(
              BtAudioDevice(
                address: addr,
                name: name,
                connected: item['connected'] == true ||
                    _asStr(item['state'], '') == 'connected',
              ),
            );
          }
        }
      }
    }

    final Map<String, Object?> wired = _asMap(conResp['wired']);
    final Map<String, Object?> wifi = _asMap(conResp['wifi']);
    final bool wiredConnected = _asStr(wired['state'], '') == 'connected';
    final bool wifiConnected = _asStr(wifi['state'], '') == 'connected';
    final Map<String, Object?> activeNet = wiredConnected ? wired : wifi;
    final Map<String, Object?> activeIpv6 = _asMap(activeNet['ipv6']);

    final List<String> savedWifi = <String>[];
    final Object? rawProfiles = profResp['profileList'];
    if (rawProfiles is List<Object?>) {
      for (final Object? item in rawProfiles) {
        if (item is Map<String, Object?>) {
          final Map<String, Object?> wp = _asMap(item['wifiProfile']);
          final String ssid = _asStr(wp['ssid'], '');
          if (ssid.isNotEmpty && !savedWifi.contains(ssid)) {
            savedWifi.add(ssid);
          }
        }
      }
    }

    final int panelUsageMinutes = _asInt(pnlResp['panelUsageTime'], 0);

    final int sleepMins = _asInt(slpResp['sleepTimeMinute'], 0);
    final int sleepSecs = _asInt(slpResp['sleepTimeSecond'], 0);
    final int totalSleepSecs = sleepMins * 60 + sleepSecs;

    final _ProcStats proc = _readProcStats();

    final Map<String, Object?> adj = _asMap(opt['adjustments']);

    return TvState(
      loaded: true,
      foregroundAppId: _asStr(fgResp['appId'], ''),
      dynamicRange: _asStr(picDim['dynamicRange'], 'sdr'),
      activeInput: _asStr(picDim['input'], 'default'),
      pictureMode: _asStr(pic['pictureMode'], 'filmMaker'),
      backlight: _asInt(pic['backlight'], 80),
      contrast: _asInt(pic['contrast'], 85),
      brightness: _asInt(pic['brightness'], 50),
      sharpness: _asInt(pic['sharpness'], 10),
      color: _asInt(pic['color'], 50),
      tint: _asInt(pic['tint'], 0),
      colorTemperature: _asInt(pic['colorTemperature'], -40),
      peakBrightness: _asStr(pic['peakBrightness'], 'off'),
      hdrDynamicToneMapping: _asStr(pic['hdrDynamicToneMapping'], 'on'),
      colorGamut: _asStr(pic['colorGamut'], 'auto'),
      truMotionMode: _asStr(pic['truMotionMode'], 'off'),
      truMotionJudder: _asInt(pic['truMotionJudder'], 0),
      truMotionBlur: _asInt(pic['truMotionBlur'], 10),
      realCinema: _asOnOff(pic['realCinema'], true),
      motionProOLED: _asStr(pic['motionProOLED'], 'off'),
      smoothGradation: _asStr(pic['smoothGradation'], 'off'),
      noiseReduction: _asStr(pic['noiseReduction'], 'off'),
      mpegNoiseReduction: _asStr(pic['mpegNoiseReduction'], 'off'),
      filmMakerModeAuto: _asOnOff(pic['filmMakerMode'], true),
      aspectRatio: _asStr(pic['aspectRatio'], '16x9'),
      energySaving: _asStr(pic['energySaving'], 'off'),
      eyeComfortMode: _asOnOff(pic['eyeComfortMode'], false),
      gameOptimization: _asOnOff(oth['gameOptimization'], true),
      gameGenre: _asStr(oth['gameGenre'], 'Standard'),
      blackStabilizer: _asInt(oth['blackStabilizer'], 10),
      whiteStabilizer: _asInt(oth['whiteStabilizer'], 10),
      lowLevelAdjustment: _asInt(oth['lowLevelAdjustment'], 0),
      inputOptimization: _asStr(oth['inputOptimization'], 'auto'),
      freesync: _asOnOff(oth['freesync'], false),
      enable144HzBooster: _asOnOff(oth['enable144HzBooster'], false),
      enableALLM: _asOnOff(oth['enableALLM'], true),
      qmsVrr: _asOnOff(oth['qmsVrr'], true),
      enableDolbyVisionPC: _asOnOff(oth['enableDolbyVisionPC'], false),
      darkMode: _asStr(oth['darkMode'], 'off'),
      blueLight: _asStr(oth['blueLight'], 'off'),
      gameScreenRatio: _asStr(oth['gameScreenRatio'], '16:9'),
      gameScreenPosition: _asStr(oth['gameScreenPosition'], 'middle'),
      aiGameSound: _asOnOff(snd['aigamesound'], true),
      vrrByPort: vrrByPort,
      volume: volume,
      muted: muted,
      soundOutput: _asStr(snd['soundOutput'], 'tv_speaker'),
      soundMode: _asStr(snd['soundMode'], 'standard'),
      supportAtmos: _asOnOff(snd['supportATMOS'], true),
      eArcSupport: _asOnOff(snd['eArcSupport'], true),
      soundOutputDigital: _asStr(snd['soundOutputDigital'], 'auto'),
      avSyncBypass: _asOnOff(snd['avSyncBypass'], false),
      audioBalance: _asInt(snd['audioBalance'], 0),
      autoVolume: _asOnOff(snd['autoVolume'], false),
      clearVoice: _asStr(snd['clearVoice'], 'off'),
      tvSetupConfiguration: _asStr(snd['tvSetupConfiguration'], 'stand'),
      tvPowerSound: _asOnOff(snd['tvPowerSound'], true),
      btDevices: btDevices,
      screenShift: _asOnOff(pic['screenShift'], true),
      logoLuminanceAdjust: _asStr(pic['logoLuminanceAdjust'], 'strong'),
      scheduledPixelCleaning: _asOnOff(pic['scheduledPixelCleaning'], false),
      oledCareMode: _asStr(oth['oledCareMode'], 'off'),
      panelUsageMinutes: panelUsageMinutes,
      hdmiPorts: hdmiPorts,
      simplinkEnable: _asOnOff(oth['simplinkEnable'], true),
      simplinkAutoPowerOn: _asOnOff(oth['simplinkAutoPowerOn'], true),
      pointerSpeed: _asStr(opt['pointerSpeed'], 'normal'),
      pointerSize: _asStr(opt['pointerSize'], 'medium'),
      networkType: wiredConnected
          ? 'wired'
          : (wifiConnected ? 'wifi' : 'none'),
      networkConnected: wiredConnected || wifiConnected,
      wifiSsid: _asStr(wifi['displayName'], _asStr(wifi['ssid'], '')),
      wifiFreqMhz: _asStr(wifi['connectedFrequency'], ''),
      wifiChannel: _asStr(wifi['connectedChannel'], ''),
      ipAddress: _asStr(activeNet['ipAddress'], '—'),
      gateway: _asStr(activeNet['gateway'], '—'),
      dns: _asStr(activeNet['dns1'], '—'),
      ipv6Address: _asStr(activeIpv6['ipAddress'], ''),
      deviceName: _asStr(net['deviceName'], 'LG webOS TV'),
      wolEnabled: _asBoolish(net['wolwowlOnOff'], true),
      allowMobileAccess: _asBoolish(net['allowMobileDeviceAccess'], true),
      ipv6Enabled: _asBoolish(net['ipv6Enable'], true),
      savedWifiProfiles: savedWifi,
      sleepTimerSeconds: totalSleepSecs,
      noSignalAutoOff: _asOnOff(tim['noSignalAutoOff'], true),
      automaticStandBy: _asStr(tim['automaticStandBy'], '8'),
      quickStartMode: _asOnOff(opt['quickStartMode'], false),
      standByLight: _asOnOff(opt['standByLight'], false),
      logoLight: _asStr(opt['logoLight'], 'off'),
      autoClock: _asOnOff(tim['autoClock'], true),
      modelName: _asStr(sysResp['modelName'], 'LG webOS TV').split('.').first,
      firmwareVersion: _asStr(sysResp['firmwareVersion'], '—'),
      webosRelease: _asStr(sysResp['sdkVersion'], '10.x'),
      serialNumber: _asStr(sysResp['serialNumber'], '—'),
      ramUsedMb: proc.ramUsedMb,
      ramTotalMb: proc.ramTotalMb,
      uptimeText: proc.uptimeText,
      highContrast: _asOnOff(opt['highContrast'], false),
      audioGuidance: _asOnOff(opt['audioGuidance'], false),
      grayscale: _asOnOff(adj['blackAndWhite'], false),
      colorInversion: _asOnOff(adj['colorInversion'], false),
      homePromotion: _asOnOff(gen['homePromotion'], false),
      screenSaverAd: _asOnOff(gen['screenSaverAd'], false),
      livePromotion: _asOnOff(opt['livePromotion'], false),
      customizedAd: _asOnOff(gen['customizedAd'], false),
    );
  }

  static Future<TvState> refreshPictureOnly(TvState current) async {
    if (!Luna.isWebOs) return current;
    final Map<String, Object?>? picResp = await Luna.call(
      _settingsGet,
      const <String, Object?>{'category': 'picture'},
    );
    if (picResp == null) return current;
    final Map<String, Object?> pic = _asMap(picResp['settings']);
    final Map<String, Object?> dim = _asMap(picResp['dimension']);
    return current.copyWith(
      dynamicRange: _asStr(dim['dynamicRange'], current.dynamicRange),
      activeInput: _asStr(dim['input'], current.activeInput),
      pictureMode: _asStr(pic['pictureMode'], current.pictureMode),
      backlight: _asInt(pic['backlight'], current.backlight),
      contrast: _asInt(pic['contrast'], current.contrast),
      brightness: _asInt(pic['brightness'], current.brightness),
      sharpness: _asInt(pic['sharpness'], current.sharpness),
      color: _asInt(pic['color'], current.color),
      tint: _asInt(pic['tint'], current.tint),
      colorTemperature: _asInt(pic['colorTemperature'], current.colorTemperature),
      peakBrightness: _asStr(pic['peakBrightness'], current.peakBrightness),
      hdrDynamicToneMapping: _asStr(
        pic['hdrDynamicToneMapping'],
        current.hdrDynamicToneMapping,
      ),
      colorGamut: _asStr(pic['colorGamut'], current.colorGamut),
      truMotionMode: _asStr(pic['truMotionMode'], current.truMotionMode),
      truMotionJudder: _asInt(pic['truMotionJudder'], current.truMotionJudder),
      truMotionBlur: _asInt(pic['truMotionBlur'], current.truMotionBlur),
      realCinema: _asOnOff(pic['realCinema'], current.realCinema),
      motionProOLED: _asStr(pic['motionProOLED'], current.motionProOLED),
      smoothGradation: _asStr(pic['smoothGradation'], current.smoothGradation),
      noiseReduction: _asStr(pic['noiseReduction'], current.noiseReduction),
      mpegNoiseReduction:
          _asStr(pic['mpegNoiseReduction'], current.mpegNoiseReduction),
      filmMakerModeAuto:
          _asOnOff(pic['filmMakerMode'], current.filmMakerModeAuto),
      aspectRatio: _asStr(pic['aspectRatio'], current.aspectRatio),
      energySaving: _asStr(pic['energySaving'], current.energySaving),
      eyeComfortMode: _asOnOff(pic['eyeComfortMode'], current.eyeComfortMode),
    );
  }

  static Future<bool> setSettings(
    String category,
    Map<String, Object?> settings,
  ) async {
    if (!Luna.isWebOs) return true;
    final Map<String, Object?>? res = await Luna.call(
      _settingsSet,
      <String, Object?>{
        'category': category,
        'settings': settings,
      },
    );
    return res?['returnValue'] == true;
  }

  static Future<bool> setVolume(int volume) async {
    if (!Luna.isWebOs) return true;
    final Map<String, Object?>? res = await Luna.call(
      'luna://com.webos.service.audio/master/setVolume',
      <String, Object?>{'volume': volume.clamp(0, 100)},
    );
    return res?['returnValue'] == true;
  }

  static Future<bool> setMute(bool mute) async {
    if (!Luna.isWebOs) return true;
    final Map<String, Object?>? res = await Luna.call(
      'luna://com.webos.service.audio/master/muteVolume',
      <String, Object?>{'mute': mute},
    );
    return res?['returnValue'] == true;
  }

  static Future<bool> turnOffScreen() async {
    if (!Luna.isWebOs) return true;
    // Brief settle delay so remote KeyUp never immediately wakes the OLED panel.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final Map<String, Object?>? res = await Luna.call(
      'luna://com.webos.service.tvpower/power/turnOffScreen',
      const <String, Object?>{'standbyMode': 'active'},
    );
    return res?['returnValue'] == true;
  }

  static Future<bool> setSleepTimer(int minutes) async {
    if (!Luna.isWebOs) return true;
    final Map<String, Object?>? res = await Luna.call(
      'luna://com.webos.service.tvReservationAgent/timer/sleep/add',
      <String, Object?>{'sleepTimeMinute': minutes},
    );
    return res?['returnValue'] == true;
  }

  static Future<bool> startPixelCleaningNow() async {
    if (!Luna.isWebOs) return true;
    final Map<String, Object?>? res = await Luna.call(
      'luna://com.webos.service.oledepl/setPixelRefresherMode',
      const <String, Object?>{'mode': 'startNow'},
    );
    return res?['returnValue'] == true;
  }

  static Future<bool> applyPictureToAllInputs() async {
    return setSettings(
      'picture',
      const <String, Object?>{'applyToAllInput': 'start'},
    );
  }

  static Future<bool> resetCurrentPictureMode() async {
    if (!Luna.isWebOs) return true;
    final Map<String, Object?>? res = await Luna.call(
      'luna://com.webos.settingsservice/resetSystemSettings',
      const <String, Object?>{
        'category': 'picture',
        'keys': <String>[
          'backlight',
          'contrast',
          'brightness',
          'sharpness',
          'color',
          'tint',
          'colorTemperature',
          'peakBrightness',
          'colorGamut',
          'truMotionMode',
          'truMotionJudder',
          'truMotionBlur',
          'realCinema',
          'smoothGradation',
          'noiseReduction',
          'mpegNoiseReduction',
        ],
      },
    );
    return res?['returnValue'] == true;
  }

  static Future<bool> switchInput(String appId) async {
    if (!Luna.isWebOs) return true;
    final Map<String, Object?>? res = await Luna.call(
      'luna://com.webos.applicationManager/launch',
      <String, Object?>{'id': appId},
    );
    return res?['returnValue'] == true;
  }

  static Future<bool> toggleBtDevice(BtAudioDevice device) async {
    if (!Luna.isWebOs) return true;
    final String method = device.connected ? 'disconnect' : 'connect';
    final Map<String, Object?>? res = await Luna.call(
      'luna://com.webos.service.btaudiosrc/$method',
      <String, Object?>{'address': device.address},
    );
    return res?['returnValue'] == true;
  }

  static Future<bool> launchApp(String appId) async {
    if (!Luna.isWebOs) return true;
    final Map<String, Object?>? res = await Luna.call(
      'luna://com.webos.applicationManager/launch',
      <String, Object?>{'id': appId},
    );
    return res?['returnValue'] == true;
  }

  static Future<bool> rebootTv() async {
    if (!Luna.isWebOs) return true;
    final Map<String, Object?>? primary = await Luna.call(
      'luna://com.webos.service.tvpower/power/reboot',
      const <String, Object?>{'reason': 'swDownload'},
    );
    if (primary?['returnValue'] == true) return true;
    final Map<String, Object?>? fallback = await Luna.call(
      'luna://com.webos.service.sleep/shutdown/machineReboot',
      const <String, Object?>{'reason': 'user'},
    );
    return fallback?['returnValue'] == true;
  }

  static Future<void> closeOverlay() async {
    if (!Luna.isWebOs) return;
    await Luna.call(
      'luna://com.webos.applicationManager/closeByAppId',
      const <String, Object?>{'id': 'com.palm.app.settings'},
    );
  }

  static Map<String, Object?> _asMap(Object? raw) {
    return raw is Map<String, Object?> ? raw : const <String, Object?>{};
  }

  static String _asStr(Object? raw, String fallback) {
    if (raw == null) return fallback;
    final String s = '$raw';
    return s.isEmpty ? fallback : s;
  }

  static int _asInt(Object? raw, int fallback) {
    if (raw is int) return raw;
    if (raw is num) return raw.round();
    if (raw is String) return int.tryParse(raw.trim()) ?? fallback;
    return fallback;
  }

  static bool _asOnOff(Object? raw, bool fallback) {
    if (raw is bool) return raw;
    if (raw is String) {
      final String low = raw.toLowerCase();
      if (low == 'on' || low == 'true' || low == '1') return true;
      if (low == 'off' || low == 'false' || low == '0') return false;
    }
    return fallback;
  }

  static bool _asBoolish(Object? raw, bool fallback) => _asOnOff(raw, fallback);

  static _ProcStats _readProcStats() {
    int totalKb = 0;
    int availKb = 0;
    try {
      for (final String line in File('/proc/meminfo').readAsLinesSync()) {
        if (line.startsWith('MemTotal:')) {
          totalKb = _parseKb(line);
        } else if (line.startsWith('MemAvailable:')) {
          availKb = _parseKb(line);
        }
      }
    } catch (_) {}

    String uptimeText = '—';
    try {
      final String raw = File('/proc/uptime').readAsStringSync().trim();
      final double? secs = double.tryParse(raw.split(' ').first);
      if (secs != null) {
        final Duration d = Duration(seconds: secs.round());
        final int h = d.inHours;
        final int m = d.inMinutes.remainder(60);
        uptimeText = h > 0 ? '${h}h ${m}m' : '${m}m';
      }
    } catch (_) {}

    final int totalMb = totalKb > 0 ? totalKb ~/ 1024 : 2048;
    final int usedMb =
        ((totalKb - availKb).clamp(0, totalKb)) ~/ 1024;
    return _ProcStats(
      ramUsedMb: usedMb,
      ramTotalMb: totalMb,
      uptimeText: uptimeText,
    );
  }

  static int _parseKb(String line) {
    final List<String> parts = line.split(RegExp(r'\s+'));
    return parts.length >= 2 ? (int.tryParse(parts[1]) ?? 0) : 0;
  }

  static TvState _mockState() {
    return const TvState(
      loaded: true,
      foregroundAppId: 'com.webos.app.hdmi2',
      dynamicRange: 'hdr',
      activeInput: 'hdmi2',
      pictureMode: 'hdrGame',
      backlight: 100,
      contrast: 100,
      brightness: 50,
      sharpness: 10,
      color: 55,
      tint: 0,
      colorTemperature: -35,
      peakBrightness: 'high',
      hdrDynamicToneMapping: 'HGIG',
      colorGamut: 'auto',
      truMotionMode: 'off',
      realCinema: true,
      filmMakerModeAuto: true,
      aspectRatio: '16x9',
      energySaving: 'off',
      gameOptimization: true,
      gameGenre: 'Standard',
      blackStabilizer: 10,
      whiteStabilizer: 10,
      inputOptimization: 'on',
      freesync: true,
      enable144HzBooster: true,
      enableALLM: true,
      qmsVrr: true,
      volume: 18,
      soundOutput: 'external_optical',
      soundMode: 'standard',
      supportAtmos: true,
      eArcSupport: true,
      soundOutputDigital: 'passThrough',
      screenShift: true,
      logoLuminanceAdjust: 'strong',
      panelUsageMinutes: 12200,
      hdmiPorts: <HdmiPortState>[
        HdmiPortState(
          portNumber: 1,
          appId: 'com.webos.app.hdmi1',
          label: 'Apple TV 4K',
          connected: true,
          detectedDevice: '',
          deepColor: '4k',
          passThrough444: true,
          vrrEnabled: false,
          freesyncOled: false,
        ),
        HdmiPortState(
          portNumber: 2,
          appId: 'com.webos.app.hdmi2',
          label: 'HDMI 2',
          connected: true,
          detectedDevice: 'Gaming PC',
          deepColor: '4k',
          passThrough444: true,
          vrrEnabled: true,
          freesyncOled: true,
        ),
        HdmiPortState(
          portNumber: 3,
          appId: 'com.webos.app.hdmi3',
          label: 'HDMI 3',
          connected: false,
          detectedDevice: '',
          deepColor: 'off',
          passThrough444: false,
          vrrEnabled: false,
          freesyncOled: false,
        ),
        HdmiPortState(
          portNumber: 4,
          appId: 'com.webos.app.hdmi4',
          label: 'HDMI 4',
          connected: true,
          detectedDevice: 'Console',
          deepColor: '4k',
          passThrough444: false,
          vrrEnabled: true,
          freesyncOled: false,
        ),
      ],
      networkType: 'wifi',
      networkConnected: true,
      wifiSsid: 'HomeWiFi_5G',
      wifiFreqMhz: '5220',
      wifiChannel: '44',
      ipAddress: '192.0.2.20',
      gateway: '192.0.2.1',
      dns: '192.0.2.1',
      deviceName: '[LG] webOS TV',
      savedWifiProfiles: <String>['HomeWiFi_5G'],
      ramUsedMb: 940,
      ramTotalMb: 2048,
      uptimeText: '2h 14m',
      modelName: 'LG webOS TV',
      firmwareVersion: '33.00.00',
      webosRelease: '10.0.0',
      serialNumber: '000000000000',
    );
  }
}

class _ProcStats {
  const _ProcStats({
    required this.ramUsedMb,
    required this.ramTotalMb,
    required this.uptimeText,
  });

  final int ramUsedMb;
  final int ramTotalMb;
  final String uptimeText;
}
