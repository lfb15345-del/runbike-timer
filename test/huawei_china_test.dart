// 華為（中国本土）版だけで出す画面の動きを確かめるテスト
// （同意画面・「不同意」のあとの確認・カメラの説明・アプリ内プライバシーポリシー）
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:runbike_app/constants/store_config.dart';
import 'package:runbike_app/huawei/camera_notice.dart';
import 'package:runbike_app/huawei/consent_gate.dart';
import 'package:runbike_app/huawei/privacy_policy_content.dart';
import 'package:runbike_app/huawei/privacy_policy_screen.dart';
import 'package:runbike_app/l10n/app_localizations.dart';

const _zhHans = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans');

Widget _app(Widget home) => MaterialApp(
      locale: _zhHans,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );

void main() {
  final l = lookupAppLocalizations(_zhHans);

  testWidgets('同意するまでアプリ本体は出ず、「同意」で本体が出る', (tester) async {
    await tester.pumpWidget(_app(const ConsentGate(child: Text('HOME'))));
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsNothing);
    expect(find.text(l.consentTitle), findsOneWidget);

    await tester.tap(find.text(l.consentAgree));
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
    expect(find.text(l.consentTitle), findsNothing);
  });

  testWidgets('「不同意」→「再次查看」で同意画面に戻る', (tester) async {
    await tester.pumpWidget(_app(const ConsentGate(child: Text('HOME'))));
    await tester.pumpAndSettle();

    await tester.tap(find.text(l.consentDisagree));
    await tester.pumpAndSettle();
    expect(find.text(l.consentDeclinedBody), findsOneWidget);
    expect(find.text(l.consentExit), findsOneWidget);

    await tester.tap(find.text(l.consentViewAgain));
    await tester.pumpAndSettle();
    expect(find.text(l.consentTitle), findsOneWidget);
    expect(find.text('HOME'), findsNothing);
  });

  testWidgets('同意画面からプライバシーポリシーを開ける', (tester) async {
    await tester.pumpWidget(_app(const ConsentGate(child: Text('HOME'))));
    await tester.pumpAndSettle();

    await tester.tap(find.text(l.consentReadPolicy));
    await tester.pumpAndSettle();
    expect(find.byType(PrivacyPolicyScreen), findsOneWidget);
    expect(find.text(PrivacyPolicyContent.title), findsOneWidget);

    // 戻ると同意画面がそのまま残っている
    Navigator.of(tester.element(find.byType(PrivacyPolicyScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.text(l.consentTitle), findsOneWidget);
  });

  testWidgets('プライバシーポリシーに8つの章と、決めていない項目の印が出る', (tester) async {
    await tester.pumpWidget(_app(const PrivacyPolicyScreen()));
    await tester.pumpAndSettle();
    for (final s in PrivacyPolicyContent.sections) {
      await tester.scrollUntilVisible(find.text(s.heading), 200);
      expect(find.text(s.heading), findsOneWidget);
    }
    expect(PrivacyPolicyContent.sections.length, 8);
    expect(PrivacyPolicyContent.intro, contains(PrivacyPolicyInfo.developerName));
  });

  testWidgets('カメラの説明:「続ける」は true、「暂不录像」は false', (tester) async {
    bool? answer;
    await tester.pumpWidget(_app(Builder(
      builder: (context) => TextButton(
        onPressed: () async => answer = await showCameraNoticeDialog(context),
        child: const Text('REC'),
      ),
    )));

    await tester.tap(find.text('REC'));
    await tester.pumpAndSettle();
    expect(find.text(l.cameraNoticeTitle), findsOneWidget);
    await tester.tap(find.text(l.cameraNoticeContinue));
    await tester.pumpAndSettle();
    expect(answer, isTrue);

    await tester.tap(find.text('REC'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.cameraNoticeLater));
    await tester.pumpAndSettle();
    expect(answer, isFalse);
  });

  testWidgets('ふつうのビルドでは、カメラの説明を出さずに進む', (tester) async {
    expect(kHuaweiBuild, isFalse);
    bool? answer;
    await tester.pumpWidget(_app(Builder(
      builder: (context) => TextButton(
        onPressed: () async => answer = await CameraNotice.confirm(context),
        child: const Text('REC'),
      ),
    )));
    await tester.tap(find.text('REC'));
    await tester.pumpAndSettle();
    expect(answer, isTrue);
    expect(find.text(l.cameraNoticeTitle), findsNothing);
  });

  test('ふつうのビルドでは、シェアの文と画像の一文は今までどおり', () {
    expect(shareFooterFor(l), l.shareFooter);
    expect(cardFooterFor(l), l.cardFooter);
  });
}
