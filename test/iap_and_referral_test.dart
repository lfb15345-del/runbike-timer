import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:runbike_app/iap/iap_manager.dart';
import 'package:runbike_app/iap/referral_tracker.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    IapManager.resetForTest();
    ReferralTracker.resetForTest();
  });

  group('既存有料購入者の自動保護（追加課金ゼロ）', () {
    test('デフォルトビルド（IAP_FREEMIUM未指定）ではIAP制限は無効', () {
      expect(IapManager.isActive, isFalse);
      expect(IapManager.isUnlocked, isTrue);
      expect(IapManager.canStartRun, isTrue);
    });

    test('v1.3.0+36 以前（build <= 36）の iOS 購入者は自動で永久フル版になる', () async {
      IapManager.isActiveOverride = true;
      await IapManager.init(
        originalVersionFetcher: () async => '36',
        hasExistingDataChecker: () async => false,
        connectStore: false,
      );
      expect(IapManager.isUnlocked, isTrue);
      expect(IapManager.canStartRun, isTrue);
    });

    test('セマンティック表記 "1.2.10" や "1.3.0" も既存購入者として保護される', () {
      expect(IapManager.isLegacyPaidVersionString('28'), isTrue);
      expect(IapManager.isLegacyPaidVersionString('36'), isTrue);
      expect(IapManager.isLegacyPaidVersionString('1.3.0'), isTrue);
      expect(IapManager.isLegacyPaidVersionString('37'), isFalse);
      expect(IapManager.isLegacyPaidVersionString('1.4.0'), isFalse);
      expect(IapManager.isLegacyPaidVersionString(null), isFalse);
    });

    test('審査・TestFlight（Apple がいつも "1.0" を返す）では購入済み扱いにせず、購入画面を出せる', () async {
      expect(IapManager.isLegacyPaidVersionString('1.0'), isFalse);
      IapManager.isActiveOverride = true;
      await IapManager.init(
        originalVersionFetcher: () async => '1.0',
        hasExistingDataChecker: () async => false,
        connectStore: false,
      );
      expect(IapManager.isUnlocked, isFalse);
      expect(IapManager.remainingRuns, 10);
    });

    test('ストアの返事が遅くても起動を待たせず、返事が来たら既存購入者を解放する', () async {
      IapManager.isActiveOverride = true;
      final reply = Completer<String?>();
      await IapManager.init(
        originalVersionFetcher: () => reply.future,
        hasExistingDataChecker: () async => false,
        connectStore: false,
        waitForStore: false,
      ).timeout(const Duration(seconds: 1));
      expect(IapManager.isUnlocked, isFalse);
      expect(IapManager.canStartRun, isTrue);

      reply.complete('30');
      await pumpEventQueue();
      expect(IapManager.isUnlocked, isTrue);
    });

    test('すでに子どもデータが入っている既存端末も自動で永久フル版になる', () async {
      IapManager.isActiveOverride = true;
      await IapManager.init(
        originalVersionFetcher: () async => null,
        hasExistingDataChecker: () async => true,
        connectStore: false,
      );
      expect(IapManager.isUnlocked, isTrue);
    });

    test('新規ユーザー（build 37・データなし）は10回無料体験でき、10回で上限に達する', () async {
      IapManager.isActiveOverride = true;
      await IapManager.init(
        originalVersionFetcher: () async => '37',
        hasExistingDataChecker: () async => false,
        connectStore: false,
      );
      expect(IapManager.isUnlocked, isFalse);
      expect(IapManager.remainingRuns, 10);

      for (var i = 0; i < 10; i++) {
        expect(IapManager.canStartRun, isTrue);
        await IapManager.recordRunUsed();
      }
      expect(IapManager.remainingRuns, 0);
      expect(IapManager.canStartRun, isFalse);
    });
  });

  group('Bigshifu 紹介コード解析とカウント送信', () {
    test('Google Play Install Referrer から bigshifu を正しく取り出せる', () {
      expect(
        ReferralTracker.parseReferrerString('utm_source=bigshifu&utm_medium=wechat'),
        'bigshifu',
      );
      expect(
        ReferralTracker.parseReferrerString('ref=BigShifu'),
        'bigshifu',
      );
      expect(
        ReferralTracker.parseReferrerString('utm_source=google-play&utm_medium=organic'),
        isNull,
      );
    });

    test('全角・大文字・スペースが混ざった入力も bigshifu に正規化される', () {
      expect(ReferralTracker.normalizeCode(' ＢｉｇＳｈｉｆｕ '), 'bigshifu');
      expect(ReferralTracker.normalizeCode('big-shifu'), 'bigshifu');
    });

    test('オフラインで失敗したカウント送信は保留され、次回起動時に自動再送される（二重送信しない）', () async {
      await ReferralTracker.setManualCode('BigShifu');
      final sentBodies = <Map<String, dynamic>>[];

      // 1回目: オフライン（503エラー）を模擬
      ReferralTracker.httpPostOverride = (_, _, _) async => http.Response('err', 503);
      final first = await ReferralTracker.reportPurchase(
        platform: 'ios',
        txId: 'tx_123456',
      );
      expect(first, isFalse);

      // 2回目: オンライン復帰 → flushPending で自動再送される
      ReferralTracker.httpPostOverride = (_, _, body) async {
        sentBodies.add(jsonDecode(body) as Map<String, dynamic>);
        return http.Response('{"ok":true,"counted":true}', 200);
      };
      final flushed = await ReferralTracker.flushPending();
      expect(flushed, isTrue);
      expect(sentBodies.length, 1);
      expect(sentBodies.first['ref'], 'bigshifu');
      expect(sentBodies.first['platform'], 'ios');
      expect(sentBodies.first['txId'], 'tx_123456');

      // 同じ txId で再度呼んでも二重送信されない
      final dup = await ReferralTracker.reportPurchase(
        platform: 'ios',
        txId: 'tx_123456',
      );
      expect(dup, isTrue);
      expect(sentBodies.length, 1);
    });
  });
}
