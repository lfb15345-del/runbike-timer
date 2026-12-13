import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_language.dart';
import 'sound_service.dart';

/// 声のカウントダウン（残りの秒数を声で読む）。
/// 子どもが画面を見なくても、耳で残り時間が分かるようにする。
/// 音は assets/voice/<言語>/<数字>.mp3（作り直しは voice/build_countdown_voice.py）
class VoiceCountdown {
  VoiceCountdown._();

  /// 声のある言語（アプリの言語と同じ6つ）
  static const List<String> languages = ['ja', 'zh', 'en', 'ko', 'th', 'de'];

  /// 選ぶ窓に出す名前（それぞれの言語で書く）
  static const Map<String, String> languageNames = {
    'ja': '日本語',
    'zh': '中文',
    'en': 'English',
    'ko': '한국어',
    'th': 'ไทย',
    'de': 'Deutsch',
  };

  /// 日本語の声のクレジット（VOICEVOX の決まりで表記が必要）
  static const String japaneseCredit = 'VOICEVOX:春日部つむぎ';

  static const String _keyLanguage = 'voice_countdown_language';
  static const String _off = 'off';

  /// いま読む言語。null = 声なし
  static String? language;

  /// 保存した設定を読む。まだ選んでいなければ、アプリの言語に合わせる
  /// （声の無い言語のときは英語）
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_keyLanguage);
    if (saved == _off) {
      language = null;
    } else if (saved != null && languages.contains(saved)) {
      language = saved;
    } else {
      language = _defaultLanguage();
    }
    _preload();
  }

  /// 言語を選び直す（null = 声なし）
  static Future<void> setLanguage(String? value) async {
    language = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, value ?? _off);
    _preload();
  }

  static String _defaultLanguage() {
    final code = AppLanguage.current.languageCode;
    return languages.contains(code) ? code : 'en';
  }

  /// その秒数を読むかどうか（60秒までは1秒ごと、120秒までは10秒ごと）
  static bool shouldSay(int seconds) =>
      seconds >= 1 &&
      (seconds <= 60 || (seconds <= 120 && seconds % 10 == 0));

  /// 残り [seconds] 秒を声で読む（声なし・読まない秒数なら何もしない）
  static void say(int seconds) {
    final lang = language;
    if (lang == null || !shouldSay(seconds)) return;
    SoundService.playVoice(_path(lang, seconds));
  }

  static String _path(String lang, int seconds) => 'voice/$lang/$seconds.mp3';

  /// 鳴らすときに遅れないよう、選んだ言語の音を前もって読み込んでおく
  static void _preload() {
    final lang = language;
    if (lang == null) return;
    final paths = [
      for (var s = 1; s <= 120; s++)
        if (shouldSay(s)) _path(lang, s),
    ];
    SoundService.preloadVoices(paths);
  }
}
