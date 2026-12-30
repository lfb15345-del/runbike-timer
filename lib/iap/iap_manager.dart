import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/database_service.dart';
import 'iap_config.dart';
import 'referral_tracker.dart';

/// App Store / Google Play 向けアプリ内課金（10回無料体験＋買い切りフル版）の管理
///
/// 大事な約束:
/// ・有料アプリ時代（v1.3.0 / build 36 以前）に購入済みのユーザーには一切追加課金しない。
///   1) iOS 16+: Apple 公式の AppTransaction.originalAppVersion <= 36 で自動判定（再インストール・機種変更もOK）
///   2) 共通: すでに子ども・走行データが入っている既存端末も自動で永久フル版にする
class IapManager {
  static const int maxFreeRuns = 10;
  static const _receiptChannel = MethodChannel('runbike/store_receipt');
  static const _keyUnlocked = 'iap_full_unlocked_v1';
  static const _keyRunsUsed = 'iap_runs_used_v1';
  static const _keyLegacyChecked = 'iap_legacy_checked_v1';

  /// UI再描画用の通知（解放状態・残回数・読み込み状態が変わったら増やす）
  static final ValueNotifier<int> version = ValueNotifier<int>(0);

  static bool _isUnlocked = false;
  static int _runsUsed = 0;
  static ProductDetails? _product;
  static bool _isBusy = false;
  static String? _lastError;
  static StreamSubscription<List<PurchaseDetails>>? _purchaseSub;

  /// テスト用オーバーライド
  @visibleForTesting
  static bool? isActiveOverride;

  /// このビルドでストアIAPフリーミアムが有効か
  static bool get isActive => isActiveOverride ?? isStoreIapFreemiumActive;

  /// 永久フル版が解放されているか
  static bool get isUnlocked => !isActive || _isUnlocked;

  /// 消費した無料体験回数
  static int get runsUsed => _runsUsed;

  /// 残りの無料体験回数（0〜10）
  static int get remainingRuns => (maxFreeRuns - _runsUsed).clamp(0, maxFreeRuns);

  /// 次の計測／練習を開始できるか
  static bool get canStartRun => !isActive || _isUnlocked || _runsUsed < maxFreeRuns;

  /// ストアから取得した現在地の価格表示（例: "¥500" / "$1.99" / "¥15"）
  static String? get localizedPrice => _product?.price;

  /// 購入・復元処理中かどうか
  static bool get isBusy => _isBusy;

  /// 直近のエラー文（成功時にクリア）
  static String? get lastError => _lastError;

  /// 起動時に1回呼ぶ
  static Future<void> init({
    Future<String?> Function()? originalVersionFetcher,
    Future<bool> Function()? hasExistingDataChecker,
    bool connectStore = true,
  }) async {
    if (!isActive) return;

    final isAndroid = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    final isIos = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

    try {
      final prefs = await SharedPreferences.getInstance();
      _isUnlocked = prefs.getBool(_keyUnlocked) ?? false;
      _runsUsed = prefs.getInt(_keyRunsUsed) ?? 0;

      // 1. 既存有料購入者の自動保護（初回のみ判定＋iOSレシート確認）
      if (!_isUnlocked) {
        final legacyPaid = await _detectLegacyPaidUser(
          prefs: prefs,
          isIos: isIos,
          originalVersionFetcher: originalVersionFetcher,
          hasExistingDataChecker: hasExistingDataChecker,
        );
        if (legacyPaid) {
          await _markUnlocked(prefs);
        }
      }

      // 2. 紹介コード（Android Install Referrer 自動取得＆未送信分の再送）
      await ReferralTracker.init(isAndroid: isAndroid);

      // 3. ストア接続（商品価格の取得と購入ストリーム監視）
      if (connectStore && (isIos || isAndroid)) {
        await _connectStore();
      }
    } catch (e) {
      debugPrint('IAP初期化エラー: $e');
    }
    version.value++;
  }

  /// 既存有料購入者（v1.3.0+36以前）かどうかを二重チェックする
  static Future<bool> _detectLegacyPaidUser({
    required SharedPreferences prefs,
    required bool isIos,
    Future<String?> Function()? originalVersionFetcher,
    Future<bool> Function()? hasExistingDataChecker,
  }) async {
    // チェックA: iOS AppTransaction の originalAppVersion（ビルド番号 <= 36 なら有料版購入者）
    if (isIos || originalVersionFetcher != null) {
      final origVer = originalVersionFetcher != null
          ? await originalVersionFetcher()
          : await _fetchIosOriginalAppVersion();
      if (isLegacyPaidVersionString(origVer)) {
        return true;
      }
    }

    // チェックB: すでにアプリに子ども登録や走行データがある既存端末（アップデート組）
    final alreadyChecked = prefs.getBool(_keyLegacyChecked) ?? false;
    if (!alreadyChecked) {
      await prefs.setBool(_keyLegacyChecked, true);
      final hasData = hasExistingDataChecker != null
          ? await hasExistingDataChecker()
          : await _hasExistingLocalData();
      if (hasData) return true;
    }

    return false;
  }

  /// AppTransaction.originalAppVersion（"36" や "1.3.0" など）が有料版時代のものか判定
  static bool isLegacyPaidVersionString(String? rawVersion) {
    if (rawVersion == null || rawVersion.trim().isEmpty) return false;
    final trimmed = rawVersion.trim();
    // 整数ビルド番号（Apple の本番環境は CFBundleVersion = "36" のような整数）
    final asInt = int.tryParse(trimmed);
    if (asInt != null) {
      return asInt > 0 && asInt <= kLastPaidOnlyBuild;
    }
    // 万が一セマンティックバージョン（"1.2.10" / "1.3.0"）が返った場合も 1.3.x 以下を既存購入者扱い
    final parts = trimmed.split('.').map((p) => int.tryParse(p) ?? 0).toList();
    if (parts.length >= 2) {
      final major = parts[0];
      final minor = parts[1];
      if (major < 1 || (major == 1 && minor <= 3)) return true;
    }
    return false;
  }

  static Future<bool> _hasExistingLocalData() async {
    try {
      final children = await DatabaseService.getChildren();
      return children.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static Future<String?> _fetchIosOriginalAppVersion() async {
    try {
      return await _receiptChannel.invokeMethod<String>('getOriginalAppVersion');
    } catch (_) {
      return null;
    }
  }

  /// 計測・練習を1回スタートしたときに消費する
  static Future<void> recordRunUsed() async {
    if (!isActive || _isUnlocked) return;
    _runsUsed++;
    version.value++;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyRunsUsed, _runsUsed);
    } catch (e) {
      debugPrint('IAP体験回数の保存エラー: $e');
    }
  }

  /// ストアの商品情報を取得し、購入結果を監視開始する
  static Future<void> _connectStore() async {
    final iap = InAppPurchase.instance;
    final available = await iap.isAvailable();
    if (!available) return;

    await _purchaseSub?.cancel();
    _purchaseSub = iap.purchaseStream.listen(
      _onPurchaseUpdated,
      onError: (Object err) {
        _isBusy = false;
        _lastError = err.toString();
        version.value++;
      },
    );

    final resp = await iap.queryProductDetails({kFullUnlockProductId});
    if (resp.productDetails.isNotEmpty) {
      _product = resp.productDetails.first;
      version.value++;
    }
  }

  /// 1タップで買い切りフル版を購入する
  static Future<bool> buyFullUnlock({String? referralCode}) async {
    if (!isActive || _isUnlocked) return true;
    if (referralCode != null) {
      await ReferralTracker.setManualCode(referralCode);
    }
    _lastError = null;
    _isBusy = true;
    version.value++;

    try {
      final iap = InAppPurchase.instance;
      if (_product == null) {
        final resp = await iap.queryProductDetails({kFullUnlockProductId});
        if (resp.productDetails.isNotEmpty) {
          _product = resp.productDetails.first;
        }
      }
      if (_product == null) {
        _isBusy = false;
        _lastError = 'store_product_not_found';
        version.value++;
        return false;
      }
      final param = PurchaseParam(productDetails: _product!);
      final started = await iap.buyNonConsumable(purchaseParam: param);
      if (!started) {
        _isBusy = false;
        version.value++;
      }
      return started;
    } catch (e) {
      _isBusy = false;
      _lastError = e.toString();
      version.value++;
      return false;
    }
  }

  /// 購入を復元する（機種変更・再インストール・旧有料購入者の救済）
  static Future<void> restorePurchases() async {
    if (!isActive) return;
    _lastError = null;
    _isBusy = true;
    version.value++;

    try {
      // iOS の場合はまず旧有料版（build <= 36）のレシート確認も行う
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        final origVer = await _fetchIosOriginalAppVersion();
        if (isLegacyPaidVersionString(origVer)) {
          final prefs = await SharedPreferences.getInstance();
          await _markUnlocked(prefs);
          _isBusy = false;
          version.value++;
          return;
        }
      }
      await InAppPurchase.instance.restorePurchases();
    } catch (e) {
      _lastError = e.toString();
    } finally {
      _isBusy = false;
      version.value++;
    }
  }

  static Future<void> _onPurchaseUpdated(List<PurchaseDetails> list) async {
    final iap = InAppPurchase.instance;
    for (final p in list) {
      if (p.productID != kFullUnlockProductId) continue;

      if (p.status == PurchaseStatus.pending) {
        _isBusy = true;
        version.value++;
        continue;
      }

      if (p.status == PurchaseStatus.error) {
        _isBusy = false;
        _lastError = p.error?.message ?? 'purchase_error';
        version.value++;
      } else if (p.status == PurchaseStatus.canceled) {
        _isBusy = false;
        version.value++;
      } else if (p.status == PurchaseStatus.purchased ||
          p.status == PurchaseStatus.restored) {
        final prefs = await SharedPreferences.getInstance();
        await _markUnlocked(prefs);
        _isBusy = false;
        _lastError = null;
        version.value++;

        // 新規購入のときだけ紹介カウントを送る（復元では二重カウントしない）
        if (p.status == PurchaseStatus.purchased) {
          final platform =
              defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';
          final txId = p.purchaseID ??
              '${platform}_${DateTime.now().millisecondsSinceEpoch}';
          unawaited(ReferralTracker.reportPurchase(
            platform: platform,
            txId: txId,
          ));
        }
      }

      if (p.pendingCompletePurchase) {
        try {
          await iap.completePurchase(p);
        } catch (e) {
          debugPrint('completePurchaseエラー: $e');
        }
      }
    }
  }

  static Future<void> _markUnlocked(SharedPreferences prefs) async {
    _isUnlocked = true;
    await prefs.setBool(_keyUnlocked, true);
  }

  @visibleForTesting
  static void resetForTest() {
    _isUnlocked = false;
    _runsUsed = 0;
    _product = null;
    _isBusy = false;
    _lastError = null;
    isActiveOverride = null;
    version.value++;
  }
}
