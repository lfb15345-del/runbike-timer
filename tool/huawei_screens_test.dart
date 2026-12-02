// 華為（中国本土）版だけで出す画面の見本画像を作る道具（実機なしで、本物の画面を描いて保存する）
//
// 実行: flutter test --no-pub tool/huawei_screens_test.dart
// 出力: ランバイク/appstore_screenshots/huawei_dialogs/zh-Hans/ に 1080x2340 のPNG
//   01_consent      最初の起動の同意画面
//   02_declined     「不同意」を押したあとの確認
//   03_camera       録画をONにしたときのカメラ・マイクの説明
//   04_policy       アプリ内のプライバシーポリシー
// 簡体字の文字は ランバイク/shot_fonts/NotoSansSC.ttf を使う（無ければ撮らない）
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:runbike_app/huawei/camera_notice.dart';
import 'package:runbike_app/huawei/consent_gate.dart';
import 'package:runbike_app/huawei/privacy_policy_screen.dart';
import 'package:runbike_app/l10n/app_localizations.dart';
import 'package:runbike_app/theme.dart';

final GlobalKey _shotKey = GlobalKey();
const String _outDir = '../appstore_screenshots/huawei_dialogs/zh-Hans';
const String _scFont = '../shot_fonts/NotoSansSC.ttf';
const _zhHans = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans');

Future<void> _loadFont(String family, String path) async {
  final file = File(path);
  if (!file.existsSync()) return;
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  await loader.load();
}

Widget _app(Widget home) => RepaintBoundary(
      key: _shotKey,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        locale: _zhHans,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );

/// Android のスマホくらいの大きさ（1080x2340）
void _usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3.0;
  tester.view.padding = const FakeViewPadding(top: 90, bottom: 60);
  tester.view.viewPadding = const FakeViewPadding(top: 90, bottom: 60);
  addTearDown(tester.view.reset);
}

Future<void> _shoot(WidgetTester tester, String name) async {
  final boundary =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(_shotKey));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('$_outDir/$name.png');
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(data!.buffer.asUint8List());
  });
}

void main() {
  final l = lookupAppLocalizations(_zhHans);
  final hasFont = File(_scFont).existsSync();

  setUpAll(() async {
    await _loadFont('Noto Sans JP', 'assets/fonts/NotoSansJP-VariableFont_wght.ttf');
    await _loadFont('Noto Sans SC', _scFont);
    final flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? 'C:/flutter';
    await _loadFont('MaterialIcons',
        '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    AppTheme.bodyFontOverride = 'Noto Sans SC';
    AppTheme.bodyFallbackOverride = const ['Noto Sans JP'];
  });

  tearDownAll(() {
    AppTheme.bodyFontOverride = null;
    AppTheme.bodyFallbackOverride = null;
  });

  testWidgets('01・02 同意画面と「不同意」のあと', (tester) async {
    _usePhoneSize(tester);
    await tester.pumpWidget(_app(const ConsentGate(child: SizedBox())));
    await tester.pumpAndSettle();
    await _shoot(tester, '01_consent');

    await tester.tap(find.text(l.consentDisagree));
    await tester.pumpAndSettle();
    await _shoot(tester, '02_declined');
  }, skip: !hasFont);

  testWidgets('03 カメラ・マイクの説明', (tester) async {
    _usePhoneSize(tester);
    await tester.pumpWidget(_app(Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => showCameraNoticeDialog(context),
            child: const Text('REC'),
          ),
        ),
      ),
    )));
    await tester.tap(find.text('REC'));
    await tester.pumpAndSettle();
    await _shoot(tester, '03_camera');
  }, skip: !hasFont);

  testWidgets('04 アプリ内のプライバシーポリシー', (tester) async {
    _usePhoneSize(tester);
    await tester.pumpWidget(_app(const PrivacyPolicyScreen()));
    await tester.pumpAndSettle();
    await _shoot(tester, '04_policy');
  }, skip: !hasFont);
}
