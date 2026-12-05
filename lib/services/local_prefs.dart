import 'dart:convert';
import 'dart:io';

import '../l10n.dart';
import 'luna.dart';

class LocalPrefs {
  const LocalPrefs({
    this.lang = 'en',
    this.accentId = 'cobalt',
  });

  final String lang;
  final String accentId;

  LocalPrefs copyWith({String? lang, String? accentId}) {
    return LocalPrefs(
      lang: lang ?? this.lang,
      accentId: accentId ?? this.accentId,
    );
  }

  static String get _path => Luna.isWebOs
      ? '/media/developer/tessera_settings/prefs.json'
      : '${Directory.systemTemp.path}/tessera_settings_prefs.json';

  static Future<LocalPrefs> load() async {
    try {
      final File file = File(_path);
      if (!file.existsSync()) return const LocalPrefs();
      final Object? decoded = jsonDecode(await file.readAsString());
      if (decoded is Map<String, Object?>) {
        return LocalPrefs(
          lang: AppLocale.fromCode(decoded['lang'] as String?).code,
          accentId: (decoded['accentId'] as String?) ?? 'cobalt',
        );
      }
    } catch (_) {}
    return const LocalPrefs();
  }

  Future<void> save() async {
    try {
      final File file = File(_path);
      await file.parent.create(recursive: true);
      await file.writeAsString(
        jsonEncode(<String, Object?>{
          'lang': lang,
          'accentId': accentId,
        }),
      );
    } catch (_) {}
  }
}
