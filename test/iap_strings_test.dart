import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:runbike_app/china_direct/unlock_dialog.dart';
import 'package:runbike_app/iap/iap_manager.dart';
import 'package:runbike_app/iap/iap_unlock_sheet.dart';
import 'package:runbike_app/l10n/app_language.dart';
import 'package:runbike_app/l10n/app_localizations.dart';
import 'package:runbike_app/theme.dart';

/// 購入画面と残り回数の帯が、どの言語でもその言語で出て、小さい画面でもはみ出さないか
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    IapManager.resetForTest();
    IapManager.isActiveOverride = true;
  });
  tearDown(IapManager.resetForTest);

  final expected = <Locale, (String, String)>{
    const Locale('ja'): ('フル版を購入する', 'フル版解放'),
    const Locale('en'): ('Unlock Full Version', 'Unlock'),
    AppLanguage.traditionalChinese: ('購買完整版', '解鎖完整版'),
    AppLanguage.simplifiedChinese: ('立即解锁完整版', '解锁完整版'),
    const Locale('ko'): ('전체 버전 구매', '전체 버전'),
    const Locale('th'): ('ซื้อเวอร์ชันเต็ม', 'ปลดล็อก'),
    const Locale('de'): ('Vollversion kaufen', 'Freischalten'),
  };

  for (final MapEntry(key: locale, value: (buy, badge)) in expected.entries) {
    testWidgets('購入画面と残り回数の帯: $locale', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light(),
        home: const Scaffold(
          body: Column(children: [
            TrialStatusBanner(),
            Expanded(child: IapUnlockSheet(trialEnded: true)),
          ]),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.text(buy), findsWidgets);
      expect(find.text(badge), findsWidgets);
      expect(find.textContaining('10/10'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
