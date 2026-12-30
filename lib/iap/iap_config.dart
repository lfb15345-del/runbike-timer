import 'package:flutter/foundation.dart' show kIsWeb;
import '../constants/store_config.dart';

/// App Store / Google Play 向け「10回無料体験＋買い切りアプリ内課金」の設定
///
/// ・無料化に切り替える v1.4.0 ビルド時に `--dart-define=IAP_FREEMIUM=true` を付けて有効化する。
/// ・それまでの通常ビルド（デフォルト false）や、中国直接配布版・華為版・Web版では動かない。
const bool kIapFreemiumEnabled =
    bool.fromEnvironment('IAP_FREEMIUM', defaultValue: false);

/// App Store Connect と Google Play Console の両方で同じ商品IDを登録する（非消費型・買い切り）
const String kFullUnlockProductId = 'runbike_full_unlock';

/// 紹介コードを入れた人だけに出す、値引き版の商品（紹介コード → 商品ID）。
/// 中身は通常のフル版と同じ。どのコードから何本売れたかは、この商品の売上本数でそのまま分かる。
/// こちらも両方のストアに同じ商品IDで登録する。
const Map<String, String> kPartnerProductIds = {
  'bigshifu': 'runbike_full_unlock_bigshifu',
};

/// 買うとフル版になる商品すべて
final Set<String> kAllUnlockProductIds = {
  kFullUnlockProductId,
  ...kPartnerProductIds.values,
};

/// 有料買い切りアプリとして配信していた最後のビルド番号（v1.3.0+36）。
/// これ以前の版を初回ダウンロードしていた既存ユーザーは、無料化後も自動で永久フル版のままにする。
const int kLastPaidOnlyBuild = 36;

/// iOS / Google Play のアプリ内課金が完了したときに紹介カウントを送る先（Cloudflare Worker）
const String kReferralConversionUrl =
    'https://runbike.hrv-research.com/api/referral-conversion';

/// このビルドでストアのアプリ内課金フリーミアム機能を使うかどうか
bool get isStoreIapFreemiumActive =>
    kIapFreemiumEnabled && !kIsWeb && !kChinaDirectBuild && !kHuaweiBuild;
