import '../l10n/app_localizations.dart';

/// どのお店向けに作ったアプリかの切り替え
///
/// 華為（AppGallery・中国本土向け）の版だけ、ビルドのときに
///   flutter build apk --release --dart-define=STORE=huawei
/// のように指定する（tool/build_huawei.ps1 がこれを付ける）。
/// 指定しないふつうのビルド（iPhone・いつもの Android・Web）は今までと何も変わらない。
const bool kHuaweiBuild = String.fromEnvironment('STORE') == 'huawei';

/// シェアの最後に付ける文
/// 華為版では App Store のリンクを外す（中国のお店は、ほかのお店への案内を嫌うため）
String shareFooterFor(AppLocalizations l) =>
    kHuaweiBuild ? l.shareFooter.split('\n').first : l.shareFooter;

/// シェア用の画像の下に出す「App Store で配信中」の一文（華為版では出さない）
String? cardFooterFor(AppLocalizations l) => kHuaweiBuild ? null : l.cardFooter;
