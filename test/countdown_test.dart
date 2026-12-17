// 計測タブの「カウントダウン」の決まりを確かめるテスト
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:runbike_app/l10n/app_localizations.dart';
import 'package:runbike_app/widgets/countdown_setting.dart';

void main() {
  group('残り時間の表示', () {
    test('分:秒で出る', () {
      expect(formatCountdown(60000), '1:00');
      expect(formatCountdown(100000), '1:40');
      expect(formatCountdown(120000), '2:00');
      expect(formatCountdown(9000), '0:09');
    });

    test('端数は切り上げ（0:01 のあと 0:00 になったら終わり）', () {
      expect(formatCountdown(59990), '1:00');
      expect(formatCountdown(2001), '0:03');
      expect(formatCountdown(1), '0:01');
      expect(formatCountdown(0), '0:00');
      expect(formatCountdown(-50), '0:00');
    });
  });

  test('声が数字を読み始めてから次の数字になるまで、画面も同じ数字のまま', () {
    for (var sec = 1; sec <= 120; sec++) {
      // 声は残りがちょうど sec 秒になったときに読み始める
      for (var ms = sec * 1000; ms > (sec - 1) * 1000; ms -= 20) {
        expect(wholeSecondsLeft(ms), sec);
      }
    }
    expect(wholeSecondsLeft(0), 0);
  });

  test('長さは10秒〜10分に収まる', () {
    expect(CountdownLength.clamp(0), 10);
    expect(CountdownLength.clamp(60), 60);
    expect(CountdownLength.clamp(9999), 600);
  });

  testWidgets('よく使う長さのボタンと −/＋ で長さが変わる', (tester) async {
    var seconds = 60;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ja'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) {
            void onChanged(int value) => setState(() => seconds = value);
            return Column(children: [
              Row(children: [
                CountdownStepButton(
                    increase: false, seconds: seconds, onChanged: onChanged),
                CountdownStepButton(
                    increase: true, seconds: seconds, onChanged: onChanged),
              ]),
              CountdownPresets(seconds: seconds, onChanged: onChanged),
            ]);
          },
        ),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('60秒'), findsOneWidget);
    expect(find.text('100秒'), findsOneWidget);
    expect(find.text('120秒'), findsOneWidget);

    await tester.tap(find.text('100秒'));
    await tester.pump();
    expect(seconds, 100);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(seconds, 110);

    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();
    expect(seconds, 90);
  });

  testWidgets('10秒より短く・10分より長くはできない', (tester) async {
    var seconds = 10;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => CountdownStepButton(
            increase: false,
            seconds: seconds,
            onChanged: (value) => setState(() => seconds = value),
          ),
        ),
      ),
    ));
    await tester.tap(find.byIcon(Icons.remove));
    await tester.pump();
    expect(seconds, 10);
  });
}
