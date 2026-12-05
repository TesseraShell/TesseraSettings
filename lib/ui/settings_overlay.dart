import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n.dart';
import '../models/setting_item.dart';
import '../models/tv_state.dart';
import '../sections/settings_sections.dart';
import '../services/game_telemetry.dart';
import '../services/local_prefs.dart';
import '../services/tv_settings_service.dart';
import '../theme/settings_theme.dart';
import 'package:tessera_ui/tessera_ui.dart';
import 'setting_item_row.dart';

enum _FocusZone { rail, content, confirm }

enum _ConfirmButton { confirm, cancel }

class SettingsOverlay extends StatefulWidget {
  const SettingsOverlay({super.key});

  @override
  State<SettingsOverlay> createState() => _SettingsOverlayState();
}

class _SettingsOverlayState extends State<SettingsOverlay>
    with WidgetsBindingObserver {
  final FocusNode _rootFocus = FocusNode(debugLabel: 'system_settings_root');
  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _rowKeys = <String, GlobalKey>{};
  final Map<String, Timer> _debounceTimers = <String, Timer>{};

  late final GameTelemetryController _telemetryController;
  GameTelemetry _telemetry = const GameTelemetry();

  TvState _tv = const TvState();
  LocalPrefs _prefs = const LocalPrefs();
  bool _refreshing = false;

  _FocusZone _zone = _FocusZone.rail;
  int _categoryIndex = 0;
  int _focusedRowIndex = 0;

  String? _expandedSelectorId;
  int _expandedOptionIndex = 0;

  SettingActionItem? _pendingConfirm;
  _ConfirmButton _confirmButton = _ConfirmButton.cancel;
  static const int _webOsBackKeyId = 0x1000001cd;

  String? _toast;
  Timer? _toastTimer;

  S get _s => S.fromCode(_prefs.lang);
  Color get _accent => SettingsTheme.accentById(_prefs.accentId);

  List<CategoryMeta> get _categories => SettingsSections.categories(_s);
  SettingsCategory get _activeCategory => _categories[_categoryIndex].category;

  SettingsCallbacks get _callbacks => SettingsCallbacks(
        setSetting: _setSetting,
        setPictureMode: _setPictureMode,
        setVolume: _setVolume,
        setMute: _setMute,
        setVrrForPort: _setVrrForPort,
        setDeepColorForPort: _setDeepColorForPort,
        set444ForPort: _set444ForPort,
        setAdjustments: _setAdjustments,
        setSleepTimer: _setSleepTimer,
        turnOffScreen: _turnOffScreen,
        startPixelCleaning: _startPixelCleaning,
        applyPictureToAllInputs: _applyPictureToAllInputs,
        resetPictureMode: _resetPictureMode,
        switchInput: _switchInput,
        toggleBtDevice: _toggleBtDevice,
        launchGameOptimizer: _launchGameOptimizer,
        rebootTv: _rebootTv,
        setLanguage: _setLanguage,
        setAccent: _setAccent,
      );

  List<SettingItem> _currentItems() => SettingsSections.build(
        _activeCategory,
        _tv,
        _telemetry,
        _prefs,
        _s,
        _callbacks,
      );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _telemetryController = GameTelemetryController(
      onUpdate: (GameTelemetry next) {
        if (mounted) setState(() => _telemetry = next);
      },
    );
    unawaited(_init());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _telemetryController.stop();
    for (final Timer t in _debounceTimers.values) {
      t.cancel();
    }
    _toastTimer?.cancel();
    _scrollController.dispose();
    _rootFocus.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    final LocalPrefs loadedPrefs = await LocalPrefs.load();
    if (!mounted) return;
    setState(() => _prefs = loadedPrefs);
    _telemetryController.start();
    await _refreshAll();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      _rootFocus.requestFocus();
      setState(() {
        _expandedSelectorId = null;
        _pendingConfirm = null;
        if (_zone == _FocusZone.confirm) _zone = _FocusZone.content;
      });
      _telemetryController.start();
      unawaited(_refreshAll());
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.inactive) {
      _telemetryController.stop();
    }
  }

  @override
  Future<bool> didPopRoute() async {
    _handleBack();
    return true;
  }

  Future<void> _refreshAll({bool showToast = false}) async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    final TvState fresh = await TvSettingsService.fetchAll();
    if (!mounted) return;
    setState(() {
      _tv = fresh;
      _refreshing = false;
    });
    if (showToast) {
      _showToast(_s.tr(ru: 'Обновлено', en: 'Updated', zh: '已更新'));
    }
  }

  void _showToast(String msg) {
    _toastTimer?.cancel();
    setState(() => _toast = msg);
    _toastTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _toast = null);
    });
  }

  void _setSetting(
    String category,
    String key,
    Object value,
    TvState Function(TvState) optimistic, {
    bool debounce = false,
  }) {
    setState(() => _tv = optimistic(_tv));

    final String timerKey = '$category.$key';
    _debounceTimers[timerKey]?.cancel();

    Future<void> commit() async {
      await TvSettingsService.setSettings(
        category,
        <String, Object?>{key: value},
      );
    }

    if (debounce) {
      _debounceTimers[timerKey] = Timer(
        const Duration(milliseconds: 65),
        () => unawaited(commit()),
      );
    } else {
      unawaited(commit());
    }
  }

  void _setPictureMode(String mode) {
    setState(() => _tv = _tv.copyWith(pictureMode: mode));
    unawaited(() async {
      await TvSettingsService.setSettings(
        'picture',
        <String, Object?>{'pictureMode': mode},
      );
      await Future<void>.delayed(const Duration(milliseconds: 120));
      final TvState updated = await TvSettingsService.refreshPictureOnly(_tv);
      if (mounted) setState(() => _tv = updated);
    }());
  }

  void _setVolume(int volume) {
    final int clamped = volume.clamp(0, 100);
    setState(() => _tv = _tv.copyWith(volume: clamped, muted: false));
    _debounceTimers['audio.volume']?.cancel();
    _debounceTimers['audio.volume'] = Timer(
      const Duration(milliseconds: 60),
      () => unawaited(TvSettingsService.setVolume(clamped)),
    );
  }

  void _setMute(bool muted) {
    setState(() => _tv = _tv.copyWith(muted: muted));
    unawaited(TvSettingsService.setMute(muted));
  }

  void _setVrrForPort(int portNumber, bool enabled) {
    final Map<String, bool> nextMap = Map<String, bool>.from(_tv.vrrByPort);
    nextMap['hdmi$portNumber'] = enabled;
    final List<HdmiPortState> nextPorts = _tv.hdmiPorts
        .map(
          (HdmiPortState p) =>
              p.portNumber == portNumber ? p.copyWith(vrrEnabled: enabled) : p,
        )
        .toList();
    setState(
      () => _tv = _tv.copyWith(vrrByPort: nextMap, hdmiPorts: nextPorts),
    );
    final Map<String, Object?> payloadMap = <String, Object?>{
      for (final MapEntry<String, bool> e in nextMap.entries)
        e.key: e.value ? 'on' : 'off',
    };
    unawaited(
      TvSettingsService.setSettings(
        'other',
        <String, Object?>{'gameMode': payloadMap},
      ),
    );
  }

  void _setDeepColorForPort(int portNumber, String deepColor) {
    final List<HdmiPortState> nextPorts = _tv.hdmiPorts
        .map(
          (HdmiPortState p) =>
              p.portNumber == portNumber ? p.copyWith(deepColor: deepColor) : p,
        )
        .toList();
    setState(() => _tv = _tv.copyWith(hdmiPorts: nextPorts));
    unawaited(
      TvSettingsService.setSettings(
        'other',
        <String, Object?>{
          'uhdDeepColor8kHDMI$portNumber': deepColor,
          'uhdDeepColorHDMI$portNumber': deepColor == 'off' ? 'off' : 'on',
        },
      ),
    );
  }

  void _set444ForPort(int portNumber, bool enabled) {
    final List<HdmiPortState> nextPorts = _tv.hdmiPorts
        .map(
          (HdmiPortState p) => p.portNumber == portNumber
              ? p.copyWith(passThrough444: enabled)
              : p,
        )
        .toList();
    setState(() => _tv = _tv.copyWith(hdmiPorts: nextPorts));
    unawaited(
      TvSettingsService.setSettings(
        'other',
        <String, Object?>{
          '444BypassHDMI$portNumber': enabled ? 'on' : 'off',
        },
      ),
    );
  }

  void _setAdjustments({bool? grayscale, bool? colorInversion}) {
    final bool nextGray = grayscale ?? _tv.grayscale;
    final bool nextInv = colorInversion ?? _tv.colorInversion;
    setState(
      () => _tv = _tv.copyWith(grayscale: nextGray, colorInversion: nextInv),
    );
    unawaited(
      TvSettingsService.setSettings(
        'option',
        <String, Object?>{
          'adjustments': <String, Object?>{
            'blackAndWhite': nextGray ? 'on' : 'off',
            'colorInversion': nextInv ? 'on' : 'off',
          },
        },
      ),
    );
  }

  void _setSleepTimer(int minutes) {
    setState(() => _tv = _tv.copyWith(sleepTimerSeconds: minutes * 60));
    unawaited(TvSettingsService.setSleepTimer(minutes));
    _showToast(
      minutes == 0
          ? _s.tr(ru: 'Таймер сна выключен', en: 'Sleep timer off', zh: '定时关机已关闭')
          : _s.tr(
              ru: 'Таймер сна: ${_s.sleepTimerLabel(minutes)}',
              en: 'Sleep timer: ${_s.sleepTimerLabel(minutes)}',
              zh: '定时关机：${_s.sleepTimerLabel(minutes)}',
            ),
    );
  }

  void _turnOffScreen() {
    _telemetryController.stop();
    unawaited(() async {
      await TvSettingsService.closeOverlay();
      await TvSettingsService.turnOffScreen();
    }());
  }

  void _startPixelCleaning() {
    _showToast(
      _s.tr(
        ru: 'Запуск очистки пикселей…',
        en: 'Starting Pixel Cleaning…',
        zh: '正在启动像素清理…',
      ),
    );
    unawaited(TvSettingsService.startPixelCleaningNow());
  }

  void _applyPictureToAllInputs() {
    unawaited(TvSettingsService.applyPictureToAllInputs());
    _showToast(
      _s.tr(
        ru: 'Применено ко всем входам',
        en: 'Applied to all inputs',
        zh: '已应用到全部输入',
      ),
    );
  }

  void _resetPictureMode() {
    unawaited(() async {
      await TvSettingsService.resetCurrentPictureMode();
      await Future<void>.delayed(const Duration(milliseconds: 160));
      final TvState updated = await TvSettingsService.refreshPictureOnly(_tv);
      if (mounted) {
        setState(() => _tv = updated);
        _showToast(
          _s.tr(
            ru: 'Режим сброшен',
            en: 'Picture mode reset',
            zh: '图像模式已重置',
          ),
        );
      }
    }());
  }

  void _switchInput(String appId) {
    _telemetryController.stop();
    unawaited(() async {
      await TvSettingsService.switchInput(appId);
      await TvSettingsService.closeOverlay();
    }());
  }

  void _toggleBtDevice(BtAudioDevice device) {
    _showToast(
      device.connected
          ? _s.tr(
              ru: 'Отключение ${device.name}…',
              en: 'Disconnecting ${device.name}…',
              zh: '正在断开 ${device.name}…',
            )
          : _s.tr(
              ru: 'Подключение ${device.name}…',
              en: 'Connecting ${device.name}…',
              zh: '正在连接 ${device.name}…',
            ),
    );
    unawaited(() async {
      await TvSettingsService.toggleBtDevice(device);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      await _refreshAll();
    }());
  }

  void _launchGameOptimizer() {
    _telemetryController.stop();
    unawaited(() async {
      await TvSettingsService.launchApp('com.webos.app.gameoptimizer');
      await TvSettingsService.closeOverlay();
    }());
  }

  void _rebootTv() {
    _showToast(
      _s.tr(ru: 'Перезагрузка ТВ…', en: 'Restarting TV…', zh: '正在重启电视…'),
    );
    unawaited(TvSettingsService.rebootTv());
  }

  void _setLanguage(String lang) {
    final LocalPrefs next = _prefs.copyWith(lang: lang);
    setState(() => _prefs = next);
    unawaited(next.save());
  }

  void _setAccent(String accentId) {
    final LocalPrefs next = _prefs.copyWith(accentId: accentId);
    setState(() => _prefs = next);
    unawaited(next.save());
  }

  List<int> _focusableIndices(List<SettingItem> items) {
    final List<int> out = <int>[];
    for (int i = 0; i < items.length; i++) {
      if (items[i].focusable) out.add(i);
    }
    return out;
  }

  void _selectCategory(int index, {bool focusContent = false}) {
    final int clamped = index.clamp(0, _categories.length - 1);
    setState(() {
      _categoryIndex = clamped;
      _expandedSelectorId = null;
      _pendingConfirm = null;
      final List<SettingItem> items = _currentItems();
      final List<int> focusables = _focusableIndices(items);
      _focusedRowIndex = focusables.isNotEmpty ? focusables.first : 0;
      _zone = focusContent ? _FocusZone.content : _FocusZone.rail;
    });
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _scrollToRow(String id) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? ctx = _rowKeys[id]?.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        );
      }
    });
  }

  void _triggerAction(SettingActionItem action) {
    if (action.confirmPrompt != null) {
      setState(() {
        _pendingConfirm = action;
        _confirmButton = _ConfirmButton.cancel;
        _zone = _FocusZone.confirm;
      });
    } else {
      action.onPressed();
    }
  }

  bool _isBackKey(LogicalKeyboardKey key) {
    return key == LogicalKeyboardKey.escape ||
        key == LogicalKeyboardKey.goBack ||
        key == LogicalKeyboardKey.browserBack ||
        key == LogicalKeyboardKey.backspace ||
        key == LogicalKeyboardKey.exit ||
        key.keyId == _webOsBackKeyId;
  }

  bool _isSelectKey(LogicalKeyboardKey key) {
    return key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.select ||
        key == LogicalKeyboardKey.space;
  }

  void _handleBack() {
    if (_zone == _FocusZone.confirm) {
      setState(() {
        _pendingConfirm = null;
        _zone = _FocusZone.content;
      });
      return;
    }
    if (_expandedSelectorId != null) {
      setState(() => _expandedSelectorId = null);
      return;
    }
    if (_zone == _FocusZone.content) {
      setState(() => _zone = _FocusZone.rail);
      return;
    }
    _telemetryController.stop();
    unawaited(TvSettingsService.closeOverlay());
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    final bool isDown = event is KeyDownEvent;
    final bool isRepeat = event is KeyRepeatEvent;
    if (!isDown && !isRepeat) return KeyEventResult.ignored;

    final LogicalKeyboardKey key = event.logicalKey;

    if (_isBackKey(key)) {
      if (isDown) _handleBack();
      return KeyEventResult.handled;
    }

    if (_zone == _FocusZone.confirm && _pendingConfirm != null) {
      if (key == LogicalKeyboardKey.arrowLeft) {
        setState(() => _confirmButton = _ConfirmButton.confirm);
      } else if (key == LogicalKeyboardKey.arrowRight) {
        setState(() => _confirmButton = _ConfirmButton.cancel);
      } else if (_isSelectKey(key) && isDown) {
        final SettingActionItem action = _pendingConfirm!;
        final bool confirmed = _confirmButton == _ConfirmButton.confirm;
        setState(() {
          _pendingConfirm = null;
          _zone = _FocusZone.content;
        });
        if (confirmed) action.onPressed();
      }
      return KeyEventResult.handled;
    }

    if (_zone == _FocusZone.rail) {
      if (key == LogicalKeyboardKey.arrowUp) {
        _selectCategory(
          (_categoryIndex - 1 + _categories.length) % _categories.length,
        );
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowDown) {
        _selectCategory((_categoryIndex + 1) % _categories.length);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowRight ||
          (_isSelectKey(key) && isDown)) {
        final List<SettingItem> items = _currentItems();
        final List<int> focusables = _focusableIndices(items);
        if (focusables.isNotEmpty) {
          setState(() {
            _zone = _FocusZone.content;
            if (!focusables.contains(_focusedRowIndex)) {
              _focusedRowIndex = focusables.first;
            }
          });
          _scrollToRow(items[_focusedRowIndex].id);
        }
        return KeyEventResult.handled;
      }
      return KeyEventResult.handled;
    }

    final List<SettingItem> items = _currentItems();
    final List<int> focusables = _focusableIndices(items);
    if (focusables.isEmpty) {
      if (key == LogicalKeyboardKey.arrowLeft) {
        setState(() => _zone = _FocusZone.rail);
      }
      return KeyEventResult.handled;
    }
    if (!focusables.contains(_focusedRowIndex)) {
      _focusedRowIndex = focusables.first;
    }
    final SettingItem current = items[_focusedRowIndex];

    if (_expandedSelectorId == current.id && current is SettingSelectorItem) {
      final int len = current.options.length;
      if (key == LogicalKeyboardKey.arrowLeft) {
        setState(() {
          _expandedOptionIndex = (_expandedOptionIndex - 1 + len) % len;
        });
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowRight) {
        setState(() {
          _expandedOptionIndex = (_expandedOptionIndex + 1) % len;
        });
        return KeyEventResult.handled;
      }
      if (_isSelectKey(key) && isDown) {
        final SelectorOption chosen = current.options[_expandedOptionIndex];
        current.onChanged(chosen.value);
        setState(() => _expandedSelectorId = null);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowUp ||
          key == LogicalKeyboardKey.arrowDown) {
        setState(() => _expandedSelectorId = null);
      } else {
        return KeyEventResult.handled;
      }
    }

    if (key == LogicalKeyboardKey.arrowUp) {
      final int pos = focusables.indexOf(_focusedRowIndex);
      if (pos > 0) {
        final int nextIdx = focusables[pos - 1];
        setState(() {
          _focusedRowIndex = nextIdx;
          _expandedSelectorId = null;
        });
        _scrollToRow(items[nextIdx].id);
      }
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.arrowDown) {
      final int pos = focusables.indexOf(_focusedRowIndex);
      if (pos < focusables.length - 1) {
        final int nextIdx = focusables[pos + 1];
        setState(() {
          _focusedRowIndex = nextIdx;
          _expandedSelectorId = null;
        });
        _scrollToRow(items[nextIdx].id);
      }
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.arrowLeft) {
      if (current is SettingSliderItem) {
        final int delta = isRepeat ? current.fastStep : current.step;
        final int next = (current.value - delta).clamp(current.min, current.max);
        if (next != current.value) current.onChanged(next);
        return KeyEventResult.handled;
      }
      if (current is SettingSelectorItem && current.options.isNotEmpty) {
        final int idx = current.currentIndex;
        final int prev =
            (idx - 1 + current.options.length) % current.options.length;
        current.onChanged(current.options[prev].value);
        return KeyEventResult.handled;
      }
      setState(() {
        _zone = _FocusZone.rail;
        _expandedSelectorId = null;
      });
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.arrowRight) {
      if (current is SettingSliderItem) {
        final int delta = isRepeat ? current.fastStep : current.step;
        final int next = (current.value + delta).clamp(current.min, current.max);
        if (next != current.value) current.onChanged(next);
        return KeyEventResult.handled;
      }
      if (current is SettingSelectorItem && current.options.isNotEmpty) {
        final int idx = current.currentIndex;
        final int next = (idx + 1) % current.options.length;
        current.onChanged(current.options[next].value);
        return KeyEventResult.handled;
      }
      if (current is SettingToggleItem && isDown) {
        current.onChanged(!current.value);
        return KeyEventResult.handled;
      }
      return KeyEventResult.handled;
    }

    if (_isSelectKey(key) && isDown) {
      switch (current) {
        case SettingToggleItem():
          current.onChanged(!current.value);
          break;
        case SettingSelectorItem():
          setState(() {
            if (_expandedSelectorId == current.id) {
              _expandedSelectorId = null;
            } else {
              _expandedSelectorId = current.id;
              _expandedOptionIndex = current.currentIndex;
            }
          });
          _scrollToRow(current.id);
          break;
        case SettingActionItem():
          _triggerAction(current);
          break;
        case SettingSliderItem():
        case SettingSectionHeader():
        case SettingSpacerItem():
        case SettingInfoCardItem():
        case SettingGameTelemetryItem():
          break;
      }
      return KeyEventResult.handled;
    }

    return KeyEventResult.handled;
  }

  HdmiPortState? _activeHdmiPort() {
    String key = _tv.activeHdmiKey;
    if (key.isEmpty && _telemetry.sourceInput.startsWith('hdmi')) {
      key = _telemetry.sourceInput;
    }
    if (key.isEmpty) return null;
    final int? numPort = int.tryParse(key.replaceFirst('hdmi', ''));
    if (numPort == null) return null;
    for (final HdmiPortState p in _tv.hdmiPorts) {
      if (p.portNumber == numPort) return p;
    }
    return null;
  }

  String _activeInputLabel(HdmiPortState? port) {
    if (port == null) {
      return _s.tr(ru: 'Приложения ТВ', en: 'TV Apps', zh: '电视应用');
    }
    final String portTag = 'HDMI ${port.portNumber}';
    final String extra = port.detectedDevice.isNotEmpty
        ? port.detectedDevice
        : (port.label.toLowerCase() != portTag.toLowerCase() ? port.label : '');
    return extra.isNotEmpty ? '$portTag · $extra' : portTag;
  }

  Widget? _buildInputScopeSubtitle() {
    if (_activeCategory != SettingsCategory.picture &&
        _activeCategory != SettingsCategory.gaming) {
      return null;
    }
    final HdmiPortState? port = _activeHdmiPort();
    final List<String> parts = <String>[_activeInputLabel(port)];
    if (_activeCategory == SettingsCategory.picture) {
      final String hdr = _telemetry.formattedHdr(_tv.dynamicRange);
      parts.add(hdr);
      final String colorFmt = _telemetry.formattedColorFormat;
      if (colorFmt.isNotEmpty) parts.add(colorFmt);
    }

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        parts.join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TesseraText.paneSubtitle,
      ),
    );
  }

  Widget _buildSignalStrip(Color accent) {
    final String hdr = _telemetry.formattedHdr(_tv.dynamicRange);
    final String res = _telemetry.formattedResolution;
    final Color resolved = tesseraResolveAccent(accent);

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: <Widget>[
        _SignalBadge(
          label: res.isNotEmpty ? '$res · $hdr' : hdr,
          bg: resolved,
          fg: Colors.white,
        ),
        if (_telemetry.hasFps)
          _SignalBadge(
            label: '${_telemetry.frameRate} FPS',
            bg: TesseraColors.tileBg,
            fg: TesseraColors.fgPrimary,
            dotColor: TesseraColors.liveGreen,
          ),
        if (_telemetry.hasVrr)
          _SignalBadge(
            label: _telemetry.formattedVrr(offLabel: _s.off),
            bg: TesseraColors.tileBg,
            fg: TesseraColors.fgSecondary,
          ),
      ],
    );
  }

  Widget _buildRailFooter() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: TesseraColors.hairline, width: 1),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _turnOffScreen,
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: TesseraColors.tileBg,
              border: Border.all(color: TesseraColors.tileEdge, width: 1),
            ),
            child: Row(
              children: <Widget>[
                const TesseraIcon(
                  TesseraIconId.sunDim,
                  size: 18,
                  color: TesseraColors.fgSecondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _s.screenOffQuick,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: TesseraText.fontFamily,
                      fontFamilyFallback: TesseraText.fontFamilyFallback,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.05,
                      color: TesseraColors.fgPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<CategoryMeta> cats = _categories;
    final List<SettingItem> items = _currentItems();
    final Color accent = _accent;
    final CategoryMeta activeMeta = cats[_categoryIndex];

    return Focus(
      focusNode: _rootFocus,
      autofocus: true,
      onKeyEvent: _onKeyEvent,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SizedBox.expand(
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: 1920,
              height: 1080,
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        _telemetryController.stop();
                        unawaited(TvSettingsService.closeOverlay());
                      },
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          width: 32,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: <Color>[
                                Colors.transparent,
                                Colors.black.withOpacity(0.55),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: 856,
                    height: 1080,
                    decoration: const BoxDecoration(
                      color: TesseraColors.sheetBg,
                      border: Border(
                        left: BorderSide(color: TesseraColors.border, width: 1),
                      ),
                    ),
                    child: TesseraSplitPane(
                      railWidth: 292,
                      railTitle: _s.appTitle,
                      railHeaderAccessory: _buildSignalStrip(accent),
                      railFooter: _buildRailFooter(),
                      categories: cats
                          .map(
                            (CategoryMeta c) => TesseraRailCategory(
                              id: c.category.name,
                              label: c.label,
                              icon: c.icon,
                            ),
                          )
                          .toList(),
                      selectedCategoryIndex: _categoryIndex,
                      railHasFocus: _zone == _FocusZone.rail,
                      accent: accent,
                      onSelectCategory: (int idx) =>
                          _selectCategory(idx, focusContent: true),
                      contentHeader: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  activeMeta.label,
                                  style: TesseraText.paneTitle,
                                ),
                              ),
                              if (_toast != null) ...<Widget>[
                                TesseraToastBanner(
                                  message: _toast!,
                                  icon: TesseraIconId.check,
                                  accent: accent,
                                ),
                                const SizedBox(width: 12),
                              ],
                              TesseraSquareIconButton(
                                icon: TesseraIconId.refresh,
                                size: 40,
                                iconSize: 18,
                                accent: _refreshing
                                    ? tesseraResolveAccent(accent)
                                    : null,
                                tooltip: _s.refresh,
                                onTap: () =>
                                    unawaited(_refreshAll(showToast: true)),
                              ),
                            ],
                          ),
                          if (_buildInputScopeSubtitle() case final Widget sub)
                            sub,
                        ],
                      ),
                      contentBody: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(32, 18, 32, 28),
                        itemCount: items.length,
                        itemBuilder: (BuildContext context, int index) {
                          final SettingItem item = items[index];
                          final GlobalKey key = _rowKeys.putIfAbsent(
                            item.id,
                            () => GlobalKey(debugLabel: item.id),
                          );
                          final bool isFocused = _zone == _FocusZone.content &&
                              index == _focusedRowIndex;
                          final bool isExpanded = _expandedSelectorId == item.id;

                          return KeyedSubtree(
                            key: key,
                            child: SettingItemRow(
                              item: item,
                              focused: isFocused,
                              expanded: isExpanded,
                              expandedOptionIndex: _expandedOptionIndex,
                              accent: accent,
                              s: _s,
                              onTap: () {
                                setState(() {
                                  _zone = _FocusZone.content;
                                  _focusedRowIndex = index;
                                  if (item is SettingSelectorItem) {
                                    if (_expandedSelectorId == item.id) {
                                      _expandedSelectorId = null;
                                    } else {
                                      _expandedSelectorId = item.id;
                                      _expandedOptionIndex = item.currentIndex;
                                    }
                                  } else {
                                    _expandedSelectorId = null;
                                  }
                                });
                                if (item is SettingActionItem) {
                                  _triggerAction(item);
                                }
                              },
                              onPickExpandedOption: (int optIdx) {
                                if (item is SettingSelectorItem &&
                                    optIdx >= 0 &&
                                    optIdx < item.options.length) {
                                  item.onChanged(item.options[optIdx].value);
                                  setState(() => _expandedSelectorId = null);
                                }
                              },
                            ),
                          );
                        },
                      ),
                      confirmBar: _pendingConfirm != null
                          ? TesseraConfirmBar(
                              prompt: _pendingConfirm!.confirmPrompt ??
                                  _pendingConfirm!.title,
                              confirmLabel: _s.confirm,
                              cancelLabel: _s.cancel,
                              focusedIndex: _confirmButton.index,
                              destructive: _pendingConfirm!.destructive,
                              accent: accent,
                              onConfirm: () {
                                final SettingActionItem act = _pendingConfirm!;
                                setState(() {
                                  _pendingConfirm = null;
                                  _zone = _FocusZone.content;
                                });
                                act.onPressed();
                              },
                              onCancel: () {
                                setState(() {
                                  _pendingConfirm = null;
                                  _zone = _FocusZone.content;
                                });
                              },
                            )
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SignalBadge extends StatelessWidget {
  const _SignalBadge({
    required this.label,
    required this.bg,
    required this.fg,
    this.dotColor,
  });

  final String label;
  final Color bg;
  final Color fg;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      color: bg,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (dotColor != null) ...<Widget>[
            Container(width: 5, height: 5, color: dotColor),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: TesseraText.fontFamily,
              fontFamilyFallback: TesseraText.fontFamilyFallback,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
              color: fg,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
