// スタート音の最後の一音と走行中BGMが重ならないよう、待ち時間（bgmDelayMs）が正しく設定されているか確かめるテスト
import 'package:flutter_test/flutter_test.dart';
import 'package:runbike_app/constants/sound_config.dart';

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
}
