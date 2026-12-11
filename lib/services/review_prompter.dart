import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/store_config.dart';

/// App Store の評価をお願いする係。
///
/// 「うれしい瞬間」にだけ、Apple 標準の評価の小窓を出す。
/// ・自己ベストを更新したとき
/// ・記録した本数が 10本・30本・100本 になったとき（使い込んでくれた人）
/// ・前回お願いしてから60日たつまでは出さない（しつこくしない）
/// ・実際に出すかどうかは最終的に Apple が決める（1年に3回まで等の制限がある）
/// ・Android は Google Play からのインストールでないと動かないため、iPhone だけで行う
class ReviewPrompter {
  static const String _lastAskedKey = 'review_last_asked_ms';
  static const String _savedRunsKey = 'review_saved_runs';
  static const Duration _interval = Duration(days: 60);

  /// この本数に届いたときにお願いする
  static const List<int> _runMilestones = [10, 30, 100];

  /// App Store の「レビューを書く」画面のURL
  static const String _writeReviewUrl =
      'https://apps.apple.com/app/id6788356167?action=write-review';

  /// 評価のお願いができる端末か（iPhone の App Store 版だけ）
  static bool get isAvailableHere =>
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.iOS &&
      !kHuaweiBuild &&
      !kChinaDirectBuild;

  /// 自己ベストを更新したとき
  static Future<void> maybeAskAfterPersonalBest() => _maybeAsk();

  /// 1本記録するたびに呼ぶ。区切りの本数に届いたらお願いする
  /// （同じ1本で自己ベストのお願いをしているときは、数えるだけにする＝二重に出さない）
  static Future<void> countRunAndMaybeAsk({bool alreadyAsking = false}) async {
    if (!isAvailableHere) return;
    try {
      final prefs = SharedPreferencesAsync();
      final count = (await prefs.getInt(_savedRunsKey) ?? 0) + 1;
      await prefs.setInt(_savedRunsKey, count);
      if (!alreadyAsking && _runMilestones.contains(count)) {
        // 記録の表示が落ち着いてから出す
        await Future.delayed(const Duration(milliseconds: 1800));
        await _maybeAsk();
      }
    } catch (e) {
      debugPrint('評価のお願い（本数）エラー: $e');
    }
  }

  /// 解析タブのボタンから: App Store の「レビューを書く」画面を開く
  static Future<void> openWriteReview() async {
    try {
      await launchUrl(Uri.parse(_writeReviewUrl),
          mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('App Store を開けませんでした: $e');
    }
  }

  static Future<void> _maybeAsk() async {
    if (!isAvailableHere) return;
    try {
      final prefs = SharedPreferencesAsync();
      final lastAskedMs = await prefs.getInt(_lastAskedKey) ?? 0;
      final now = DateTime.now();
      final lastAsked = DateTime.fromMillisecondsSinceEpoch(lastAskedMs);
      if (now.difference(lastAsked) < _interval) return;

      final review = InAppReview.instance;
      if (!await review.isAvailable()) return;
      await prefs.setInt(_lastAskedKey, now.millisecondsSinceEpoch);
      await review.requestReview();
    } catch (e) {
      debugPrint('評価のお願いエラー: $e');
    }
  }
}
