import '../l10n/app_localizations.dart';

/// どのお店向けに作ったアプリかの切り替え
///
/// ・華為（AppGallery・中国本土向け）: --dart-define=STORE=huawei
/// ・中国直接配布APK（10回無料体験＋解除コード）: --dart-define=STORE=china_direct
/// 指定しないふつうのビルド（iPhone・Google Play・Web）は今までと何も変わらない。
const bool kHuaweiBuild = String.fromEnvironment('STORE') == 'huawei';
const bool kChinaDirectBuild =
    String.fromEnvironment('STORE') == 'china_direct';

/// 中国直接配布APK専用: 解除コード検証用の秘密鍵と購入ページURL
/// ソースコードには書かず、ビルド時に --dart-define で注入する
const String kUnlockSecret = String.fromEnvironment('UNLOCK_SECRET');
const String kCheckoutUrl = String.fromEnvironment('CHECKOUT_URL');

/// App Store の案内を出さない中国向けビルドかどうか
bool get _omitAppStoreLink => kHuaweiBuild || kChinaDirectBuild;

/// シェアの最後に付ける文
/// 中国向け版では App Store のリンクを外す
String shareFooterFor(AppLocalizations l) =>
    _omitAppStoreLink ? l.shareFooter.split('\n').first : l.shareFooter;

/// シェア用の画像の下に出す「App Store で配信中」の一文（中国向け版では出さない）
String? cardFooterFor(AppLocalizations l) =>
    _omitAppStoreLink ? null : l.cardFooter;
