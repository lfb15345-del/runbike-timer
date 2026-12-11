// 「自分の音」（使う人が自分で用意したスタート音）の決まりを確かめるテスト
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:runbike_app/constants/sound_config.dart';
import 'package:runbike_app/l10n/app_localizations.dart';
import 'package:runbike_app/l10n/labels.dart';
import 'package:runbike_app/screens/custom_sound_screen.dart';
import 'package:runbike_app/services/custom_sound_store.dart';

void main() {
  group('自分の音のスタート音', () {
    test('合図の位置がそのまま「GO!までの時間」になる', () {
      final sound = CustomSoundStore.build('/tmp/start.mp3', 12300, 14262);
      expect(sound.key, SoundConfig.customKey);
      expect(sound.filePath, '/tmp/start.mp3');
      expect(sound.assetPath, isNull);
      expect(sound.offsetMs, 12300);
      expect(sound.hasAudio, isTrue);
    });

    test('サイレントは鳴らす音がない', () {
      expect(SoundConfig.silent.hasAudio, isFalse);
      expect(SoundConfig.basic.hasAudio, isTrue);
    });

    test('走行中BGMは、合図のあとの音が鳴り終わってから（最大5秒）', () {
      // 合図のあと 1.962秒 残っている → 0.25秒の余裕を足して 2.212秒
      expect(CustomSoundStore.bgmDelayFor(14262, 12300), 2212);
      // 合図が最後なら、余裕の0.25秒だけ
      expect(CustomSoundStore.bgmDelayFor(10000, 10000), 250);
      // 合図のあとに長い音楽が続いても、5秒より長くは待たない
      expect(CustomSoundStore.bgmDelayFor(60000, 10000), 5000);
      // おかしな値（合図が長さより後ろ）でも0より小さくならない
      expect(CustomSoundStore.bgmDelayFor(5000, 9000), 0);
    });

    test('よく使われる大会のスタート音と同じ長さなら、合図の位置が自動で決まる', () {
      // 以前アプリに入っていた音の長さぴったり → アプリの3種類と同じ合図の位置
      expect(CustomSoundStore.knownGoMsFor(14263), SoundConfig.basic.offsetMs);
      expect(CustomSoundStore.knownGoMsFor(19200), SoundConfig.finalRace.offsetMs);
      expect(CustomSoundStore.knownGoMsFor(23745), SoundConfig.semiFinal.offsetMs);
      // スマホや形式で長さが少しずれても（0.3秒まで）分かる
      expect(CustomSoundStore.knownGoMsFor(14100), 10600);
      expect(CustomSoundStore.knownGoMsFor(19480), 15500);
      // 長さが違う音は自動では決めない（自分で「今！」で合わせる）
      expect(CustomSoundStore.knownGoMsFor(14600), isNull);
      expect(CustomSoundStore.knownGoMsFor(30000), isNull);
    });

    test('ボタンの名前が各言語で出る', () {
      expect(Labels.startSound(lookupAppLocalizations(const Locale('ja')), 'custom'),
          '自分の音');
      expect(Labels.startSound(lookupAppLocalizations(const Locale('en')), 'custom'),
          'My sound');
      expect(
          Labels.startSound(
              lookupAppLocalizations(
                  const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')),
              'custom'),
          '自訂');
    });
  });

  testWidgets('設定画面: ファイルを選ぶまでは「今！」も「保存する」も押せない', (tester) async {
    CustomSoundStore.current = null;
    await tester.pumpWidget(const MaterialApp(
      locale: Locale('ja'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CustomSoundScreen(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('自分のスタート音'), findsOneWidget);
    expect(find.text('ファイルを選ぶ'), findsOneWidget);
    expect(find.text('まだ合わせていません'), findsOneWidget);

    FilledButton button(String label) => tester.widget<FilledButton>(
        find.ancestor(of: find.text(label), matching: find.byType(FilledButton)));
    expect(button('今！').onPressed, isNull);
    expect(button('保存する').onPressed, isNull);
  });
}
