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
  /// ストアから取れた商品（商品ID → 商品）
  static Map<String, ProductDetails> _products = {};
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
  static String? get localizedPrice => _products[kFullUnlockProductId]?.price;

  /// 紹介コードを入れた人の値引き後の価格。コードが違う・商品が取れていないときは null
  static String? partnerPrice(String? code) => _partnerProduct(code)?.price;

  static ProductDetails? _partnerProduct(String? code) =>
      _products[kPartnerProductIds[ReferralTracker.normalizeCode(code)]];

  /// ストアから商品の情報を取り直す
  static Future<void> _loadProducts(InAppPurchase iap) async {
    final resp = await iap.queryProductDetails(kAllUnlockProductIds);
    if (resp.productDetails.isEmpty) return;
    _products = {for (final p in resp.productDetails) p.id: p};
    version.value++;
  }

  /// 購入・復元処理中かどうか
  static bool get isBusy => _isBusy;

  /// 直近のエラー文（成功時にクリア）
  static String? get lastError => _lastError;

  /// 起動時に1回呼ぶ
  ///
  /// [waitForStore] を false にすると、端末内の確認だけ待って戻り、
  /// ストアやサーバーとの通信は裏で続ける（電波の弱い練習場所でも、すぐ起動できるように）。
  static Future<void> init({
    Future<String?> Function()? originalVersionFetcher,
    Future<bool> Function()? hasExistingDataChecker,
    bool connectStore = true,
    bool waitForStore = true,
  }) async {
    if (!isActive) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      _isUnlocked = prefs.getBool(_keyUnlocked) ?? false;
      _runsUsed = prefs.getInt(_keyRunsUsed) ?? 0;

      // 端末内の記録だけで分かる既存購入者（アップデート組）は、ここで解放する
      if (!_isUnlocked &&
          await _hasLegacyLocalData(prefs, hasExistingDataChecker)) {
        await _markUnlocked(prefs);
      }
    } catch (e) {
      debugPrint('IAP初期化エラー: $e');
    }
    version.value++;

    final online = _initOnline(
      originalVersionFetcher: originalVersionFetcher,
      connectStore: connectStore,
    );
    if (waitForStore) {
      await online;
    } else {
      unawaited(online);
    }
  }

  /// 通信が要る準備（Apple の購入記録・紹介コード・商品の価格）
  static Future<void> _initOnline({
    Future<String?> Function()? originalVersionFetcher,
    required bool connectStore,
  }) async {
    final isAndroid = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    final isIos = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

    try {
      // 1. 再インストール・機種変更した既存購入者（iOS）を Apple の購入記録で見分ける
      if (!_isUnlocked && (isIos || originalVersionFetcher != null)) {
        final origVer = originalVersionFetcher != null
            ? await originalVersionFetcher()
            : await _fetchIosOriginalAppVersion();
        if (isLegacyPaidVersionString(origVer)) {
          await _markUnlocked(await SharedPreferences.getInstance());
          version.value++;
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

  /// すでに子ども登録や走行データがある既存端末（アップデート組）か。
  /// この版の最初の起動のときだけ見る（あとで登録した新しい人を購入済み扱いにしないため）
  static Future<bool> _hasLegacyLocalData(
    SharedPreferences prefs,
    Future<bool> Function()? hasExistingDataChecker,
  ) async {
    if (prefs.getBool(_keyLegacyChecked) ?? false) return false;
    await prefs.setBool(_keyLegacyChecked, true);
    return hasExistingDataChecker != null
        ? await hasExistingDataChecker()
        : await _hasExistingLocalData();
  }

  /// AppTransaction.originalAppVersion（"36" や "1.3.0" など）が有料版時代のものか判定
  static bool isLegacyPaidVersionString(String? rawVersion) {
    if (rawVersion == null || rawVersion.trim().isEmpty) return false;
    final trimmed = rawVersion.trim();
    // Apple のテスト環境（審査・TestFlight）は、だれにでも必ず "1.0" を返す。
    // これを購入済み扱いにすると、審査の人に購入画面が出ない。
    if (trimmed == '1.0') return false;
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

    await _loadProducts(iap);
  }

  /// 1タップで買い切りフル版を購入する（紹介コードが合っていれば、値引き版の商品で買う）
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
      final wantsPartner = kPartnerProductIds
          .containsKey(ReferralTracker.normalizeCode(referralCode));
      if (_products[kFullUnlockProductId] == null ||
          (wantsPartner && _partnerProduct(referralCode) == null)) {
        await _loadProducts(iap);
      }
      final product =
          _partnerProduct(referralCode) ?? _products[kFullUnlockProductId];
      if (product == null) {
        _isBusy = false;
        _lastError = 'store_product_not_found';
        version.value++;
        return false;
      }
      final param = PurchaseParam(productDetails: product);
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
    for (final p in list) {
      if (!kAllUnlockProductIds.contains(p.productID)) continue;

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
            product: p.productID,
          ));
        }
      }

      if (p.pendingCompletePurchase) {
        try {
          await InAppPurchase.instance.completePurchase(p);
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
  static void setProductsForTest(List<ProductDetails> products) {
    _products = {for (final p in products) p.id: p};
    version.value++;
  }

  @visibleForTesting
  static Future<void> handlePurchasesForTest(List<PurchaseDetails> list) =>
      _onPurchaseUpdated(list);

  @visibleForTesting
  static void resetForTest() {
    _isUnlocked = false;
    _runsUsed = 0;
    _products = {};
    _isBusy = false;
    _lastError = null;
    isActiveOverride = null;
    version.value++;
  }
}
