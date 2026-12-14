import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_tes_iq/widgets/profile_credits_card.dart';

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
  Widget wrapCard({
    required int iqPro,
    required int wartegg,
    required int eqSq,
    required bool isRestoring,
    required VoidCallback onRestorePressed,
  }) {
    return EasyLocalization(
      supportedLocales: const [Locale('id')],
      path: 'assets/lang',
      fallbackLocale: const Locale('id'),
      startLocale: const Locale('id'),
      assetLoader: const _LocalJsonAssetLoader(),
      child: Builder(
        builder: (context) => MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ProfileCreditsCard(
                iqProCredits: iqPro,
                warteggCredits: wartegg,
                eqSqCredits: eqSq,
                isRestoring: isRestoring,
                onRestorePressed: onRestorePressed,
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('ProfileCreditsCard renders balances and fires restore on tap', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();

    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    int taps = 0;

    await tester.pumpWidget(
      wrapCard(
        iqPro: 10,
        wartegg: 5,
        eqSq: 3,
        isRestoring: false,
        onRestorePressed: () => taps++,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Saldo Kredit & Pembelian'), findsOneWidget);
    expect(find.text('IQ PRO'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Pulihkan Pembelian'), findsOneWidget);

    await tester.tap(find.text('Pulihkan Pembelian'));
    await tester.pump();
    expect(taps, 1);

    await tester.pumpWidget(
      wrapCard(
        iqPro: 10,
        wartegg: 5,
        eqSq: 3,
        isRestoring: true,
        onRestorePressed: () => taps++,
      ),
    );
    await tester.pump();

    expect(
      find.text('Memeriksa transaksi tertunda di Google Play...'),
      findsOneWidget,
    );
    final btn = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(btn.onPressed, isNull);
  });
}
