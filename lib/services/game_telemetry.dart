import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'luna.dart';

class GameTelemetry {
  const GameTelemetry({
    this.frameRate = 0,
    this.vrrType = 'off',
    this.width = 0,
    this.height = 0,
    this.hdrType = 'none',
    this.audioCodec = '',
    this.pixelEncoding = '',
    this.rgbRange = '',
    this.sourceInput = '',
  });

  final int frameRate;
  final String vrrType;
  final int width;
  final int height;
  final String hdrType;
  final String audioCodec;
  final String pixelEncoding;
  final String rgbRange;
  final String sourceInput;

  bool get hasFps => frameRate > 0;
  bool get hasResolution => width > 0 && height > 0;
  bool get hasVrr => vrrType.isNotEmpty && vrrType.toLowerCase() != 'off';

  String get formattedColorFormat {
    if (pixelEncoding.isEmpty || pixelEncoding.toUpperCase() == 'UNKNOWN') {
      return '';
    }
    final String enc = pixelEncoding.toUpperCase() == 'RGB'
        ? 'RGB'
        : pixelEncoding;
    final String range = rgbRange.toUpperCase() == 'FULL'
        ? 'Full'
        : (rgbRange.toUpperCase() == 'LIMITED' ? 'Limited' : '');
    return range.isNotEmpty ? '$enc $range' : enc;
  }

  String get formattedResolution {
    if (!hasResolution) return '';
    if (width >= 3800 && height >= 2100) return '4K';
    if (width >= 2500 && height >= 1400) return '1440p';
    if (width >= 1900 && height >= 1060) return '1080p';
    if (width >= 1260 && height >= 700) return '720p';
    return '${width}×$height';
  }

  String formattedHdr(String fallbackDynamicRange) {
    final String low = hdrType.toLowerCase();
    if (low.contains('dolby')) return 'Dolby Vision';
    if (low.contains('hdr10')) return 'HDR10';
    if (low == 'hlg') return 'HLG';
    if (low == 'hdr') return 'HDR';
    switch (fallbackDynamicRange) {
      case 'dolbyHdr':
        return 'Dolby Vision';
      case 'hdr':
        return 'HDR';
      default:
        return 'SDR';
    }
  }

  String formattedVrr({required String offLabel}) {
    final String low = vrrType.toLowerCase();
    if (low.isEmpty || low == 'off') return offLabel;
    if (low.contains('gsync') || low.contains('g-sync')) return 'G-SYNC';
    if (low.contains('freesync')) return 'FreeSync';
    if (low == 'vrr' || low == 'on') return 'VRR';
    return vrrType.toUpperCase();
  }

  String get formattedAudioCodec {
    if (audioCodec.isEmpty) return '';
    final String up = audioCodec.toUpperCase();
    if (up.contains('UNKNOWN') || up.contains('UNKONWN') || up == 'NONE') {
      return '';
    }
    if (up.contains('ATMOS')) return 'Dolby Atmos';
    if (up.contains('EAC3') || up.contains('DDP')) return 'Dolby Digital+';
    if (up.contains('AC3') || up.contains('DOLBY')) return 'Dolby Digital';
    if (up.contains('DTS')) return 'DTS';
    if (up.contains('PCM') || up.contains('LPCM')) return 'PCM';
    return audioCodec.replaceAll('_', ' ');
  }

  GameTelemetry copyWith({
    int? frameRate,
    String? vrrType,
    int? width,
    int? height,
    String? hdrType,
    String? audioCodec,
    String? pixelEncoding,
    String? rgbRange,
    String? sourceInput,
  }) {
    return GameTelemetry(
      frameRate: frameRate ?? this.frameRate,
      vrrType: vrrType ?? this.vrrType,
      width: width ?? this.width,
      height: height ?? this.height,
      hdrType: hdrType ?? this.hdrType,
      audioCodec: audioCodec ?? this.audioCodec,
      pixelEncoding: pixelEncoding ?? this.pixelEncoding,
      rgbRange: rgbRange ?? this.rgbRange,
      sourceInput: sourceInput ?? this.sourceInput,
    );
  }
}

class GameTelemetryController {
  GameTelemetryController({required this.onUpdate});

  final void Function(GameTelemetry telemetry) onUpdate;

  static const String _lunaSend = '/usr/bin/luna-send';

  GameTelemetry _current = const GameTelemetry();
  bool _running = false;
  String? _activeBroadcastId;
  Process? _bindProc;
  final List<Process> _pipelineProcs = <Process>[];
  Timer? _fallbackTimer;

  GameTelemetry get current => _current;

  void start() {
    if (_running) return;
    _running = true;

    if (!Luna.isWebOs) {
      _emit(
        const GameTelemetry(
          frameRate: 120,
          vrrType: 'gsync',
          width: 3840,
          height: 2160,
          hdrType: 'HDR10',
          audioCodec: 'PCM',
          pixelEncoding: 'RGB',
          rgbRange: 'FULL',
          sourceInput: 'hdmi2',
        ),
      );
      return;
    }

    unawaited(_pollVideoOutputFallback());
    _fallbackTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) {
        if (_activeBroadcastId == null) {
          unawaited(_pollVideoOutputFallback());
        }
      },
    );
    unawaited(_startBindStream());
  }

  void stop() {
    _running = false;
    _fallbackTimer?.cancel();
    _fallbackTimer = null;
    _killPipelineProcs();
    _bindProc?.kill(ProcessSignal.sigkill);
    _bindProc = null;
    _activeBroadcastId = null;
  }

  void _emit(GameTelemetry next) {
    _current = next;
    onUpdate(next);
  }

  void _killPipelineProcs() {
    for (final Process p in _pipelineProcs) {
      try {
        p.kill(ProcessSignal.sigkill);
      } catch (_) {}
    }
    _pipelineProcs.clear();
  }

  Future<void> _pollVideoOutputFallback() async {
    if (!_running) return;
    final Map<String, Object?>? res = await Luna.call(
      'luna://com.webos.service.videooutput/getStatus',
      const <String, Object?>{},
      timeout: const Duration(seconds: 2),
    );
    if (!_running || res == null) return;
    final Object? videoList = res['video'];
    if (videoList is! List<Object?>) return;
    for (final Object? entry in videoList) {
      if (entry is Map<String, Object?> && entry['sink'] == 'MAIN') {
        final int w = _asInt(entry['width']);
        final int h = _asInt(entry['height']);
        final int fps = _asInt(entry['frameRate']);
        final String contentType =
            entry['contentType'] is String ? entry['contentType'] as String : '';
        final Map<String, Object?> vi = entry['videoInfo'] is Map<String, Object?>
            ? entry['videoInfo'] as Map<String, Object?>
            : const <String, Object?>{};
        final String hdr =
            vi['hdrType'] is String ? vi['hdrType'] as String : '';
        final String pix = vi['pixelEncoding'] is String
            ? vi['pixelEncoding'] as String
            : '';
        final String range =
            vi['rgbRange'] is String ? vi['rgbRange'] as String : '';
        final bool freesyncActive = _asInt(vi['freesyncEnabled']) == 1;

        _emit(
          _current.copyWith(
            width: w > 0 ? w : _current.width,
            height: h > 0 ? h : _current.height,
            frameRate: (_activeBroadcastId == null && fps > 0)
                ? fps
                : (_current.frameRate == 0 && fps > 0 ? fps : _current.frameRate),
            hdrType: hdr.isNotEmpty ? hdr : _current.hdrType,
            pixelEncoding: pix.isNotEmpty ? pix : _current.pixelEncoding,
            rgbRange: range.isNotEmpty ? range : _current.rgbRange,
            vrrType: (_current.vrrType == 'off' && freesyncActive)
                ? 'freesync'
                : _current.vrrType,
            sourceInput: contentType.toLowerCase().startsWith('hdmi')
                ? contentType.toLowerCase()
                : _current.sourceInput,
          ),
        );
        break;
      }
    }
  }

  Future<void> _startBindStream() async {
    final Process? proc = await _spawnSubscribe(
      'luna://com.webos.service.utp.extinputs/bind',
      const <String, Object?>{'subscribe': true},
      (Map<String, Object?> msg) {
        if (!_running) return;
        final Object? bid = msg['broadcastId'];
        if (bid is String && bid.isNotEmpty && bid != _activeBroadcastId) {
          _activeBroadcastId = bid;
          unawaited(_subscribePipeline(bid));
        }
      },
    );
    if (!_running) {
      proc?.kill(ProcessSignal.sigkill);
      return;
    }
    _bindProc = proc;
  }

  Future<void> _subscribePipeline(String pipelineId) async {
    _killPipelineProcs();
    if (!_running) return;

    final Process? vrrProc = await _spawnSubscribe(
      'luna://com.webos.service.utp.extinputs/getVRRInfo',
      <String, Object?>{
        'pipelineId': pipelineId,
        'mode': 'GameOptimizer',
        'interval': 500,
        'subscribe': true,
      },
      (Map<String, Object?> msg) {
        if (!_running) return;
        final Object? info = msg['vrrInfo'];
        if (info is Map<String, Object?>) {
          final int? fps = info['frameRate'] is num
              ? (info['frameRate'] as num).round()
              : null;
          final String? vrr = info['vrrType'] is String
              ? info['vrrType'] as String
              : null;
          _emit(
            _current.copyWith(
              frameRate: fps ?? _current.frameRate,
              vrrType: vrr ?? _current.vrrType,
            ),
          );
        }
      },
    );
    if (vrrProc != null) _pipelineProcs.add(vrrProc);

    final Process? vidProc = await _spawnSubscribe(
      'luna://com.webos.service.utp.extinputs/getVideoInfo',
      <String, Object?>{
        'pipelineId': pipelineId,
        'subscribe': true,
      },
      (Map<String, Object?> msg) {
        if (!_running) return;
        final Object? vi = msg['videoInfo'];
        if (vi is Map<String, Object?>) {
          final Object? video = vi['video'];
          if (video is Map<String, Object?>) {
            final int w = _asInt(video['width']);
            final int h = _asInt(video['height']);
            final String? hdr = video['hdrType'] is String
                ? video['hdrType'] as String
                : null;
            _emit(
              _current.copyWith(
                width: w > 0 ? w : _current.width,
                height: h > 0 ? h : _current.height,
                hdrType: hdr ?? _current.hdrType,
              ),
            );
          }
        }
      },
    );
    if (vidProc != null) _pipelineProcs.add(vidProc);

    final Process? audProc = await _spawnSubscribe(
      'luna://com.webos.service.utp.extinputs/getCurrentAudioCodecType',
      <String, Object?>{
        'pipelineId': pipelineId,
        'subscribe': true,
      },
      (Map<String, Object?> msg) {
        if (!_running) return;
        final Object? codec = msg['audioCodecType'];
        if (codec is String && codec.isNotEmpty) {
          _emit(_current.copyWith(audioCodec: codec));
        }
      },
    );
    if (audProc != null) _pipelineProcs.add(audProc);
  }

  Future<Process?> _spawnSubscribe(
    String uri,
    Map<String, Object?> payload,
    void Function(Map<String, Object?> json) onMessage,
  ) async {
    if (!_running || !Luna.isWebOs) return null;
    final String encoded = jsonEncode(payload).replaceAll("'", "'\\''");
    final String cmd = "exec $_lunaSend -i '$uri' '$encoded' < /dev/null";
    final Process proc;
    try {
      proc = await Process.start(
        '/bin/sh',
        <String>['-c', cmd],
        workingDirectory: '/',
      );
    } on ProcessException {
      return null;
    }

    unawaited(proc.stderr.drain<void>());
    final _JsonChunkSplitter splitter = _JsonChunkSplitter();
    proc.stdout.transform(utf8.decoder).listen(
      (String chunk) {
        if (!_running) return;
        for (final Map<String, Object?> obj in splitter.add(chunk)) {
          onMessage(obj);
        }
      },
      onError: (_) {},
      cancelOnError: true,
    );
    return proc;
  }

  static int _asInt(Object? raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.round();
    if (raw is String) return int.tryParse(raw.trim()) ?? 0;
    return 0;
  }
}

class _JsonChunkSplitter {
  final StringBuffer _buf = StringBuffer();
  int _depth = 0;
  bool _inString = false;
  bool _escaped = false;

  List<Map<String, Object?>> add(String chunk) {
    final List<Map<String, Object?>> out = <Map<String, Object?>>[];
    for (int i = 0; i < chunk.length; i++) {
      final String ch = chunk[i];
      if (_depth == 0) {
        if (ch == '{') {
          _depth = 1;
          _buf.clear();
          _buf.write(ch);
          _inString = false;
          _escaped = false;
        }
        continue;
      }
      _buf.write(ch);
      if (_inString) {
        if (_escaped) {
          _escaped = false;
        } else if (ch == r'\') {
          _escaped = true;
        } else if (ch == '"') {
          _inString = false;
        }
      } else {
        if (ch == '"') {
          _inString = true;
        } else if (ch == '{') {
          _depth++;
        } else if (ch == '}') {
          _depth--;
          if (_depth == 0) {
            try {
              final Object? decoded = jsonDecode(_buf.toString());
              if (decoded is Map<String, Object?>) {
                out.add(decoded);
              }
            } on FormatException {
            }
            _buf.clear();
          }
        }
      }
    }
    return out;
  }
}
