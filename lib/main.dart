import 'package:flutter/material.dart';
import 'package:tessera_ui/tessera_ui.dart';

import 'ui/settings_overlay.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadWebOsCjkFont();
  runApp(const TesseraSettingsApp());
}

class TesseraSettingsApp extends StatelessWidget {
  const TesseraSettingsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TesseraSettings',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.transparent,
        canvasColor: Colors.transparent,
        fontFamily: TesseraText.fontFamily,
        fontFamilyFallback: TesseraText.fontFamilyFallback,
      ),
      home: const SettingsOverlay(),
    );
  }
}
