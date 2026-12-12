import 'dart:math' as math;

import 'package:shared_preferences/shared_preferences.dart';

/// インターバル練習の中身（1本ごとの「走る秒数」と「休む秒数」）
///
/// - 「いつも同じ」: 全部の本が同じ秒数
/// - 「自分のメニュー」: 1本ずつ秒数を変えられる。最初は「だんだん長くなる」並び
///
/// 最後の1本のあとは休まずに終わるので、最後の本の「休む」は使わない。
class IntervalPlan {
  /// 1本ごとの走る秒数（1本目が [0]）
  final List<int> runs;

  /// 1本ごとの休む秒数（その本を走ったあとの休み）
  final List<int> rests;

  IntervalPlan(List<int> runs, List<int> rests)
      : runs = List.of(runs),
        rests = List.of(rests);

  // --- 決まりごと ---
  static const int stepSec = 5; // −/＋ 1回で変わる秒数
  static const int minSec = 5;
  static const int maxSec = 600; // 10分まで
  static const int minRounds = 1;
  static const int maxRounds = 20;

  static int clampSec(int sec) => sec.clamp(minSec, maxSec).toInt();

  /// 全部の本が同じ秒数
  factory IntervalPlan.same(int runSec, int restSec, int count) =>
      IntervalPlan(List.filled(count, runSec), List.filled(count, restSec));

  /// 「自分のメニュー」の最初の中身: 1本ごとに10秒ずつ長くなる（20秒 → 90秒、休みは40秒）
  /// 少しずつ負荷を上げていく練習（有酸素）向け
  factory IntervalPlan.buildUp() => IntervalPlan(
        List.generate(8, (i) => 20 + 10 * i),
        List.filled(8, 40),
      );

  int get count => runs.length;

  /// n本目（1から数える）の走る秒数
  int runOf(int round) => runs[(round - 1).clamp(0, count - 1)];

  /// n本目（1から数える）のあとの休む秒数
  int restOf(int round) => rests[(round - 1).clamp(0, count - 1)];

  /// 全部の本が同じ秒数か
  bool get isUniform =>
      runs.every((sec) => sec == runs.first) &&
      rests.every((sec) => sec == rests.first);

  /// 合計の秒数（最後の本のあとは休まない）
  int get totalSec {
    var total = 0;
    for (var i = 0; i < count; i++) {
      total += runs[i];
      if (i < count - 1) total += rests[i];
    }
    return total;
  }

  /// 一番長い走る秒数（棒グラフの高さをそろえるのに使う）
  int get maxRun => runs.reduce(math.max);

  /// n本目（0から数える）の秒数を変える
  void setRound(int index, {int? run, int? rest}) {
    if (run != null) runs[index] = clampSec(run);
    if (rest != null) rests[index] = clampSec(rest);
  }

  /// 本数を変える。増やすときは、最後の2本の「のび方」をそのまま続ける
  /// （20, 30 で終わっていたら次は 40）。減らすときは後ろから消す
  void setCount(int newCount) {
    final target = newCount.clamp(minRounds, maxRounds).toInt();
    while (count > target) {
      runs.removeLast();
      rests.removeLast();
    }
    while (count < target) {
      final last = runs.last;
      final step = count >= 2 ? last - runs[count - 2] : 0;
      runs.add(clampSec(last + step));
      rests.add(rests.last);
    }
  }

  // --- 保存（「20,30,40」のような文字にして覚える） ---
  static String _join(List<int> list) => list.join(',');

  static List<int>? _split(String? text) {
    if (text == null || text.isEmpty) return null;
    final list = <int>[];
    for (final part in text.split(',')) {
      final value = int.tryParse(part);
      if (value == null) return null;
      list.add(clampSec(value));
    }
    return list;
  }

  /// 保存しておいた中身を読み出す（無い・壊れているときは null）
  static IntervalPlan? load(SharedPreferences prefs, String key) {
    final runs = _split(prefs.getString('${key}_runs'));
    final rests = _split(prefs.getString('${key}_rests'));
    if (runs == null || rests == null) return null;
    if (runs.isEmpty || runs.length != rests.length) return null;
    if (runs.length > maxRounds) return null;
    return IntervalPlan(runs, rests);
  }

  void save(SharedPreferences prefs, String key) {
    prefs.setString('${key}_runs', _join(runs));
    prefs.setString('${key}_rests', _join(rests));
  }
}
