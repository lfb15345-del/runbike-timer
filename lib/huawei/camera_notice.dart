import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/store_config.dart';
import '../l10n/app_localizations.dart';

/// 華為（中国本土）版だけ: カメラ・マイク・写真の許可を求める前に、何に使うかを説明する
///
/// 中国のお店の審査は「OSの許可の画面より先に、使い道を説明すること」を求めるため。
/// ・録画スイッチを初めてONにしたときに1回だけ出す（「続ける」を選んだら次からは出さない）
/// ・「今は録画しない」を選んだら、カメラは起動せず、スイッチはOFFのまま
///   （次にスイッチをONにしたとき、もう一度説明を出す）
/// ・ふつうのビルド（iPhone・いつもの Android・Web）では何もしないで true を返す
class CameraNotice {
  static const String _acceptedKey = 'camera_notice_accepted_v1';

  /// カメラを使ってよければ true
  static Future<bool> confirm(BuildContext context) async {
    if (!kHuaweiBuild || kIsWeb) return true;
    var accepted = false;
    try {
      accepted = await SharedPreferencesAsync().getBool(_acceptedKey) ?? false;
    } catch (e) {
      debugPrint('カメラ説明の読み込みエラー: $e');
    }
    if (accepted) return true;
    if (!context.mounted) return false;
    final ok = await showCameraNoticeDialog(context);
    if (ok) {
      try {
        await SharedPreferencesAsync().setBool(_acceptedKey, true);
      } catch (e) {
        debugPrint('カメラ説明の保存エラー: $e');
      }
    }
    return ok;
  }
}

/// 説明の小窓。「続ける」なら true、「今は録画しない」なら false
Future<bool> showCameraNoticeDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      final l = AppLocalizations.of(ctx);
      return AlertDialog(
        icon: const Icon(Icons.videocam_outlined, size: 36),
        title: Text(l.cameraNoticeTitle),
        content: Text(l.cameraNoticeBody,
            style: const TextStyle(fontSize: 15, height: 1.6)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            style: TextButton.styleFrom(foregroundColor: Colors.grey.shade700),
            child: Text(l.cameraNoticeLater),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.cameraNoticeContinue),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
