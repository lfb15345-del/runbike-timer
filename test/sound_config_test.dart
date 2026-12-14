// スタート音の最後の一音と走行中BGMが重ならないよう、待ち時間（bgmDelayMs）が正しく設定されているか確かめるテスト
import 'package:flutter_test/flutter_test.dart';
import 'package:runbike_app/constants/sound_config.dart';
import 'package:runbike_app/services/custom_sound_store.dart';

void main() {
  group('スタート音ごとのBGM開始待ち時間（bgmDelayMs）', () {
    test('サイレントはスタート音がないので待ち時間0msで即BGM開始', () {
      expect(SoundConfig.silent.bgmDelayMs, 0);
    });

    test('基本・決勝・準決勝はGO音（約1.95秒）が鳴り終わるまで待つ', () {
      for (final sound in [
        SoundConfig.basic,
        SoundConfig.finalRace,
        SoundConfig.semiFinal,
      ]) {
        expect(
          sound.bgmDelayMs,
          greaterThanOrEqualTo(2000),
          reason: '${sound.key} の最後の一音とBGMが重ならないこと',
        );
      }
    });

    test('BMXと全ランダム候補は長音＋反響（約2.5秒）が終わるまで待つ', () {
      expect(SoundConfig.bmx.bgmDelayMs, greaterThanOrEqualTo(2500));
      for (final variant in SoundConfig.bmxVariants) {
        expect(
          variant.bgmDelayMs,
          greaterThanOrEqualTo(2500),
          reason: '${variant.assetPath} の長音とBGMが重ならないこと',
        );
      }
      // ランダム選択（forPlay）経由でも必ず待ち時間が保たれること
      for (var i = 0; i < 20; i++) {
        final picked = SoundConfig.forPlay(SoundConfig.bmx);
        expect(picked.bgmDelayMs, greaterThanOrEqualTo(2500));
      }
    });
  });

  group('前回選んだ音を key から戻す（アプリを開き直したとき）', () {
    test('走行中BGMは key から同じ曲に戻り、知らない key は「なし」', () {
      for (final bgm in MeasureBgmConfig.all) {
        expect(MeasureBgmConfig.byKey(bgm.key), bgm);
      }
      expect(MeasureBgmConfig.byKey(null), MeasureBgmConfig.none);
      expect(MeasureBgmConfig.byKey('???'), MeasureBgmConfig.none);
    });

    test('スタート音は key から同じ音に戻り、まだ選んでいなければ基本音', () {
      for (final sound in SoundConfig.all) {
        expect(CustomSoundStore.restore(sound.key), sound);
      }
      expect(CustomSoundStore.restore(null), SoundConfig.basic);
    });

    test('「自分の音」は読み込めていればそれ、無くなっていれば基本音', () {
      CustomSoundStore.current = null;
      expect(CustomSoundStore.restore(SoundConfig.customKey), SoundConfig.basic);
      final custom = CustomSoundStore.build('/tmp/start.mp3', 12300, 14262);
      CustomSoundStore.current = custom;
      expect(CustomSoundStore.restore(SoundConfig.customKey), custom);
      CustomSoundStore.current = null;
    });
  });
}
