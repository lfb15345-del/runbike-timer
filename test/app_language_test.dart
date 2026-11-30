// 端末の言語から、アプリの表示言語が正しく決まるかを確かめるテスト
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:runbike_app/l10n/app_language.dart';
import 'package:runbike_app/l10n/app_localizations.dart';

void main() {
  Locale zh({String? script, String? country}) => Locale.fromSubtags(
      languageCode: 'zh', scriptCode: script, countryCode: country);

  group('中国語の字の種類', () {
    test('中国本土のiPhone（zh-Hans-CN）は簡体字', () {
      expect(AppLanguage.resolve([zh(script: 'Hans', country: 'CN')]),
          AppLanguage.simplifiedChinese);
    });

    test('台湾・香港のiPhone（zh-Hant-TW / zh-Hant-HK）は繁体字', () {
      expect(AppLanguage.resolve([zh(script: 'Hant', country: 'TW')]),
          AppLanguage.traditionalChinese);
      expect(AppLanguage.resolve([zh(script: 'Hant', country: 'HK')]),
          AppLanguage.traditionalChinese);
    });

    test('字の種類が無いときは地域で決める（ブラウザの zh-TW / zh-CN など）', () {
      expect(AppLanguage.resolve([zh(country: 'TW')]),
          AppLanguage.traditionalChinese);
      expect(AppLanguage.resolve([zh(country: 'HK')]),
          AppLanguage.traditionalChinese);
      expect(AppLanguage.resolve([zh(country: 'MO')]),
          AppLanguage.traditionalChinese);
      expect(AppLanguage.resolve([zh(country: 'CN')]),
          AppLanguage.simplifiedChinese);
      expect(AppLanguage.resolve([zh(country: 'SG')]),
          AppLanguage.simplifiedChinese);
      expect(AppLanguage.resolve([zh()]), AppLanguage.simplifiedChinese);
    });

    test('香港で簡体字を選んでいる人（zh-Hans-HK）は簡体字', () {
      expect(AppLanguage.resolve([zh(script: 'Hans', country: 'HK')]),
          AppLanguage.simplifiedChinese);
    });
  });

  group('ほかの言語は今までどおり', () {
    test('日本語・英語・タイ語・韓国語・ドイツ語', () {
      for (final code in ['ja', 'en', 'th', 'ko', 'de']) {
        expect(AppLanguage.resolve([Locale(code, 'XX')]), Locale(code));
      }
    });

    test('対応していない言語は、次の候補か英語になる', () {
      expect(AppLanguage.resolve([const Locale('fr'), const Locale('ja')]),
          const Locale('ja'));
      expect(AppLanguage.resolve([const Locale('fr')]), const Locale('en'));
      expect(AppLanguage.resolve(null), const Locale('en'));
    });
  });

  group('画面に出る文', () {
    test('簡体字と繁体字で、それぞれの字の文が出る', () {
      final hans = lookupAppLocalizations(AppLanguage.simplifiedChinese);
      final hant = lookupAppLocalizations(AppLanguage.traditionalChinese);
      expect(hans.appTitle, '平衡车计时器');
      expect(hans.tabMeasure, '计时');
      expect(hant.appTitle, '滑步車計時器');
      expect(hant.tabMeasure, '計時');
    });
  });
}
