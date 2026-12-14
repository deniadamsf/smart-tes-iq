import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_tes_iq/widgets/pro_certificate_canvas.dart';

Future<bool> _loadSdkTestFonts() async {
  Directory? fontsDir;
  final sep = Platform.pathSeparator;

  final envRoot = Platform.environment['FLUTTER_ROOT'];
  if (envRoot != null && envRoot.isNotEmpty) {
    final candidate = Directory(
      '$envRoot${sep}bin${sep}cache${sep}artifacts${sep}material_fonts',
    );
    if (candidate.existsSync()) {
      fontsDir = candidate;
    }
  }

  if (fontsDir == null) {
    Directory dir = File(Platform.resolvedExecutable).parent;
    for (int i = 0; i < 10; i++) {
      final candidate1 = Directory(
        '${dir.path}${sep}bin${sep}cache${sep}artifacts${sep}material_fonts',
      );
      if (candidate1.existsSync()) {
        fontsDir = candidate1;
        break;
      }
      final candidate2 = Directory(
        '${dir.path}${sep}artifacts${sep}material_fonts',
      );
      if (candidate2.existsSync()) {
        fontsDir = candidate2;
        break;
      }
      final parent = dir.parent;
      if (parent.path == dir.path) break;
      dir = parent;
    }
  }

  if (fontsDir == null) return false;

  final roboto = FontLoader('Roboto');
  bool addedRoboto = false;
  for (final name in const [
    'roboto-regular.ttf',
    'roboto-medium.ttf',
    'roboto-bold.ttf',
    'roboto-black.ttf',
  ]) {
    final file = File('${fontsDir.path}$sep$name');
    if (file.existsSync()) {
      roboto.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
      addedRoboto = true;
    }
  }
  if (!addedRoboto) return false;
  await roboto.load();

  final iconsFile = File('${fontsDir.path}${sep}materialicons-regular.otf');
  if (iconsFile.existsSync()) {
    final icons = FontLoader('MaterialIcons');
    icons.addFont(
      Future.value(ByteData.sublistView(iconsFile.readAsBytesSync())),
    );
    await icons.load();
  }

  if (Platform.isWindows) {
    final winDir = Platform.environment['WINDIR'] ?? r'C:\Windows';
    final serif = FontLoader('serif');
    bool addedSerif = false;
    for (final name in const [
      'georgia.ttf',
      'georgiab.ttf',
      'georgiai.ttf',
      'georgiaz.ttf',
    ]) {
      final f = File('$winDir${sep}Fonts$sep$name');
      if (f.existsSync()) {
        serif.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
        addedSerif = true;
      }
    }
    if (addedSerif) {
      await serif.load();
    }
  }

  return true;
}

class _LocalJsonAssetLoader extends AssetLoader {
  const _LocalJsonAssetLoader();

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async {
    final file = File('$path/${locale.languageCode}.json');
    if (!file.existsSync()) return null;
    return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  }
}

void main() {
  testWidgets('ProCertificateCanvas renders cleanly with QR & VERIFIED seal', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();

    tester.view.physicalSize = const Size(1400, 2000);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final bool fontsLoaded = (await tester.runAsync(_loadSdkTestFonts)) ?? false;

    final boundaryKey = GlobalKey();

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('id')],
        path: 'assets/lang',
        fallbackLocale: const Locale('id'),
        startLocale: const Locale('id'),
        assetLoader: const _LocalJsonAssetLoader(),
        child: Builder(
          builder: (context) => MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: fontsLoaded ? ThemeData(fontFamily: 'Roboto') : null,
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            home: Scaffold(
              body: Center(
                child: RepaintBoundary(
                  key: boundaryKey,
                  child: ProCertificateCanvas(
                    participantName: 'Budi Santoso',
                    iqScore: 128,
                    iqCategory: 'Superior',
                    totalCorrect: 92,
                    totalQuestions: 114,
                    testDate: DateTime(2026, 12, 14, 13, 30),
                    certCode: 'STIQ-261214-8K4MP',
                    verifyUrl:
                        'https://smarttesiq.cellanoma.my.id/verify/STIQ-261214-8K4MP',
                    moduleScores: const [
                      {'name': 'Analogi Verbal (PRO)', 'score': 17, 'total': 20},
                      {'name': 'Deret Angka (PRO)', 'score': 20, 'total': 25},
                      {'name': 'Penalaran Logis (PRO)', 'score': 21, 'total': 25},
                      {
                        'name': 'Spasial (Gambar) (PRO)',
                        'score': 15,
                        'total': 20,
                      },
                      {
                        'name': 'Klasifikasi Gambar (PRO)',
                        'score': 19,
                        'total': 24,
                      },
                    ],
                    langCode: 'id',
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/icon.png'),
        boundaryKey.currentContext!,
      );
    });
    await tester.pumpAndSettle();

    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.text('128'), findsOneWidget);
    expect(find.text('SUPERIOR'), findsOneWidget);
    expect(find.byType(Image), findsAtLeastNWidgets(2));

    await tester.runAsync(() async {
      final boundary = boundaryKey.currentContext!.findRenderObject()!
          as RenderRepaintBoundary;
      final ui.Image image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      expect(byteData, isNotNull);

      final bytes = byteData!.buffer.asUint8List();
      expect(bytes.length, greaterThan(5000));
      expect(bytes[0], 0x89);
      expect(bytes[1], 0x50);
      expect(bytes[2], 0x4E);
      expect(bytes[3], 0x47);

      const exportPath = String.fromEnvironment('EXPORT_CERT_PREVIEW_PATH');
      if (exportPath.isNotEmpty) {
        final outFile = File(exportPath);
        await outFile.parent.create(recursive: true);
        await outFile.writeAsBytes(bytes);
      }
    });
  });
}
