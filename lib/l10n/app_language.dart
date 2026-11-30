import 'dart:ui';

/// 端末の言語設定から、アプリで使う言語を決める。
/// 対応: 日本語・英語・中国語（繁体字・簡体字）・タイ語・韓国語・ドイツ語。それ以外の言語は英語で表示する。
class AppLanguage {
  AppLanguage._();

  static const List<String> supportedCodes = ['ja', 'en', 'zh', 'th', 'ko', 'de'];

  /// 繁体字（台湾・香港・マカオ向け）
  static const Locale traditionalChinese =
      Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant');

  /// 簡体字（中国本土・シンガポールなど向け）
  static const Locale simplifiedChinese =
      Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans');

  /// 字の種類が書かれていないときに、繁体字と見なす地域
  static const Set<String> _traditionalRegions = {'TW', 'HK', 'MO'};

  /// 起動時に決めた言語（テーマのフォント選びなどで使う）
  static Locale current = const Locale('ja');

  /// 端末の「優先する言語」を上から順に見て、最初に対応しているものを使う
  static Locale resolve(List<Locale>? deviceLocales) {
    for (final locale in deviceLocales ?? const <Locale>[]) {
      final code = locale.languageCode;
      if (!supportedCodes.contains(code)) continue;
      if (code == 'zh') return _resolveChinese(locale);
      return Locale(code);
    }
    return const Locale('en');
  }

  /// 中国語は、字の種類（繁体字／簡体字）を見て分ける。
  /// 字の種類が書かれていないときは地域で決め、どちらも分からなければ簡体字にする。
  static Locale _resolveChinese(Locale locale) {
    if (locale.scriptCode == 'Hant') return traditionalChinese;
    if (locale.scriptCode == 'Hans') return simplifiedChinese;
    if (_traditionalRegions.contains(locale.countryCode)) {
      return traditionalChinese;
    }
    return simplifiedChinese;
  }

  static bool get isJapanese => current.languageCode == 'ja';

  /// 録画を保存する写真アルバムの名前
  static String get albumName => isJapanese ? 'ランバイクタイマー' : 'Runbike Timer';
}
