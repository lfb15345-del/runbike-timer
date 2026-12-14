import 'dart:math';

/// スタート音の定義（1音 = ファイル + オフセット + 表示名）
/// これまで計測画面と練習画面に別々に書かれていた定義をここに一元化
class StartSound {
  final String key; // DB保存用の識別子
  final String label; // 画面に表示する名前
  final String? assetPath; // null = サイレント（音なし）
  final String? filePath; // 「自分の音」: スマホの中に保存した音のファイル（assetPath の代わり）
  final int offsetMs; // 音声再生開始からGO!までの時間
  final int bgmDelayMs; // GO!から走行中BGMを鳴らし始めるまでの待ち時間（最後の一音と重ならないようにする）

  const StartSound({
    required this.key,
    required this.label,
    this.assetPath,
    this.filePath,
    required this.offsetMs,
    this.bgmDelayMs = 0,
  });

  /// 鳴らす音があるか（サイレント以外）
  bool get hasAudio => assetPath != null || filePath != null;

  /// Web版（Web Audio API）用のファイル名（例: start02.mp3）
  String? get webFilename => assetPath?.replaceFirst('sounds/', '');
}

/// アプリで使う全スタート音のカタログ
class SoundConfig {
  static const silent = StartSound(
    key: 'silent',
    label: 'サイレント',
    assetPath: null,
    offsetMs: 0,
    bgmDelayMs: 0,
  );
  static const basic = StartSound(
    key: 'basic',
    label: '基本',
    assetPath: 'sounds/start02.mp3',
    offsetMs: 10600,
    // GO!の「ポーン」は約1.95秒続く。余韻と再生のわずかなずれを見込んで2.2秒待つ
    bgmDelayMs: 2200,
  );
  static const finalRace = StartSound(
    key: 'final',
    label: '決勝',
    assetPath: 'sounds/start01.mp3',
    offsetMs: 15500,
    bgmDelayMs: 2200,
  );
  static const semiFinal = StartSound(
    key: 'semi',
    label: '準決勝',
    assetPath: 'sounds/start03.mp3',
    offsetMs: 20050,
    bgmDelayMs: 2200,
  );

  /// BMX式ランダムスタート（UCIルールのゲート合図: ピッ・ピッ・ピッ・ピーー）
  /// 画面では1つのボタン。実際に鳴らす音は、待ち時間の違う6種類から毎回ランダムに選ぶ
  /// （ここの assetPath / offsetMs は代表値。鳴らすときは forPlay() で選び直す）
  static const bmx = StartSound(
    key: 'bmx',
    label: 'BMX',
    assetPath: 'sounds/bmx_1.wav',
    offsetMs: 5084,
    // BMXの長音（2.25秒）＋反響（約2.5秒まで）が終わってからBGMを始める
    bgmDelayMs: 2700,
  );

  /// BMXの音の種類（ファイル名と、再生開始から「ピーー」が鳴り始めるまでの時間）
  /// 待ち時間: 1.5秒 + ランダム0.1〜2.7秒（UCIルール）→ ピッ(0) ピッ(120) ピッ(240) ピーー(360ms〜2.25秒)
  static const bmxVariants = [
    StartSound(key: 'bmx', label: 'BMX', assetPath: 'sounds/bmx_1.wav', offsetMs: 5084, bgmDelayMs: 2700),
    StartSound(key: 'bmx', label: 'BMX', assetPath: 'sounds/bmx_2.wav', offsetMs: 5584, bgmDelayMs: 2700),
    StartSound(key: 'bmx', label: 'BMX', assetPath: 'sounds/bmx_3.wav', offsetMs: 6084, bgmDelayMs: 2700),
    StartSound(key: 'bmx', label: 'BMX', assetPath: 'sounds/bmx_4.wav', offsetMs: 6584, bgmDelayMs: 2700),
    StartSound(key: 'bmx', label: 'BMX', assetPath: 'sounds/bmx_5.wav', offsetMs: 7184, bgmDelayMs: 2700),
    StartSound(key: 'bmx', label: 'BMX', assetPath: 'sounds/bmx_6.wav', offsetMs: 7684, bgmDelayMs: 2700),
  ];

  static final Random _random = Random();

  /// 実際に鳴らす音を決める（BMXのときだけ、毎回ランダムに1つ選ぶ）
  static StartSound forPlay(StartSound sound) => sound.key == bmx.key
      ? bmxVariants[_random.nextInt(bmxVariants.length)]
      : sound;

  /// 「自分の音」（使う人が自分で用意した音のファイル）の key。
  /// 中身は CustomSoundStore が持つ（ファイルの場所と「ポーン」の位置は人によって違うため）
  static const customKey = 'custom';

  /// 画面に並べる順
  static const all = [silent, basic, finalRace, semiFinal, bmx];

  /// 先読みしておく音（BMXの全種類を含む）
  static List<StartSound> get allFiles => [
        ...all.where((s) => s.key != bmx.key),
        ...bmxVariants,
      ];

  /// key から StartSound を引く（見つからなければ基本音）
  static StartSound byKey(String key) =>
      all.firstWhere((s) => s.key == key, orElse: () => basic);
}

/// 計測中に流すBGM（走行の疾走感演出用）の定義
/// 曲はいずれも DOVA-SYNDROME のフリー素材（商用利用OK・クレジット不要）
class MeasureBgm {
  final String key;
  final String label;
  final String? filename; // assets/sounds/ 直下のファイル名。null = BGMなし

  const MeasureBgm({required this.key, required this.label, this.filename});
}

/// 計測中BGMのカタログ
class MeasureBgmConfig {
  static const none = MeasureBgm(key: 'none', label: 'なし', filename: null);
  static const speed =
      MeasureBgm(key: 'speed', label: 'スピード', filename: 'upbeat.mp3');
  static const rock =
      MeasureBgm(key: 'rock', label: 'ロック', filename: 'bgm_rock.mp3');
  static const bit8 =
      MeasureBgm(key: '8bit', label: '8ビット', filename: 'bgm_8bit.mp3');

  /// 画面に並べる順
  static const all = [none, speed, rock, bit8];

  /// key から曲を引く（見つからなければ「なし」）
  static MeasureBgm byKey(String? key) =>
      all.firstWhere((b) => b.key == key, orElse: () => none);
}
