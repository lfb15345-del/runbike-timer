import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/store_config.dart';
import 'unlock_code.dart';

/// 中国直接配布APK向けの「10回無料体験＋解除コード」管理
///
/// ・ふつうのビルド（iOS・Google Play・Web・華為）では一切動かない
/// ・端末内の SharedPreferences だけで完結（完全オフライン）
class TrialManager {
  static const int maxFreeRuns = 10;
  static const String _keyRunsUsed = 'china_direct_runs_used_v1';
  static const String _keyUnlockedCode = 'china_direct_unlocked_code_v1';

  /// 状態が変わったとき画面を再描画するための通知
  static final ValueNotifier<int> version = ValueNotifier<int>(0);

  static int _runsUsed = 0;
  static String? _unlockedCode;

  /// 中国直接配布ビルドのときだけ有効
  static bool get isActive => kChinaDirectBuild;

  /// すでに解除コードで永久解放されているか
  static bool get isUnlocked => !isActive || _unlockedCode != null;

  /// これまでに使った体験回数
  static int get runsUsed => _runsUsed;

  /// 残りの無料体験回数（0〜10）
  static int get remainingRuns => (maxFreeRuns - _runsUsed).clamp(0, maxFreeRuns);

  /// 次の計測／練習を開始できるか
  static bool get canStartRun => !isActive || isUnlocked || _runsUsed < maxFreeRuns;

  /// アプリ起動時に1回呼ぶ（保存済みの体験回数・解除状態を読み込む）
  static Future<void> init() async {
    if (!isActive) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      _runsUsed = prefs.getInt(_keyRunsUsed) ?? 0;
      final savedCode = prefs.getString(_keyUnlockedCode);
      if (savedCode != null && UnlockCode.verify(savedCode, kUnlockSecret)) {
        _unlockedCode = savedCode;
      }
      version.value++;
    } catch (e) {
      debugPrint('体験状態の読み込みエラー: $e');
    }
  }

  /// 計測または練習を1回スタートしたときに記録する
  static Future<void> recordRunUsed() async {
    if (!isActive || isUnlocked) return;
    _runsUsed++;
    version.value++;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyRunsUsed, _runsUsed);
    } catch (e) {
      debugPrint('体験回数の保存エラー: $e');
    }
  }

  /// 解除コードを入力して検証・保存する（成功なら true）
  static Future<bool> tryUnlock(String rawCode, {String? secretOverride}) async {
    final secret = secretOverride ?? kUnlockSecret;
    if (!UnlockCode.verify(rawCode, secret)) return false;
    final body = UnlockCode.normalizeBody(rawCode)!;
    final formatted = UnlockCode.format(body);
    _unlockedCode = formatted;
    version.value++;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyUnlockedCode, formatted);
    } catch (e) {
      debugPrint('解除状態の保存エラー: $e');
    }
    return true;
  }

  /// テスト用リセット
  @visibleForTesting
  static void resetForTest() {
    _runsUsed = 0;
    _unlockedCode = null;
    version.value++;
  }
}
