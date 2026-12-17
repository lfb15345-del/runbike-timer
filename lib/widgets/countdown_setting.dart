import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme.dart';
import 'select_pill.dart';

/// 残り時間を「あと何秒」に直す（端数は切り上げ）。
/// 画面の数字と声の読み上げが1秒ずれないよう、どちらもこれを使う
int wholeSecondsLeft(int remainingMs) =>
    remainingMs <= 0 ? 0 : (remainingMs + 999) ~/ 1000;

/// カウントダウンの残り時間の表示（例: 1:00 / 0:09）。
/// 端数は切り上げ（キッチンタイマーと同じく「0:01」のあと0になったら終わり）
String formatCountdown(int remainingMs) {
  final totalSec = wholeSecondsLeft(remainingMs);
  final minutes = totalSec ~/ 60;
  final seconds = totalSec % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}

/// カウントダウンの長さの決まり
class CountdownLength {
  CountdownLength._();

  /// よく使う長さ（ボタンで一発で選べる）
  static const List<int> presets = [60, 100, 120];
  static const int step = 10; // −/＋ 1回で変わる秒数
  static const int min = 10;
  static const int max = 600; // 10分まで

  /// 範囲の中に収める
  static int clamp(int seconds) => seconds.clamp(min, max).toInt();
}

/// よく使う長さ（60・100・120秒）のボタンの列
class CountdownPresets extends StatelessWidget {
  final int seconds; // いまの長さ
  final ValueChanged<int> onChanged;

  const CountdownPresets({
    super.key,
    required this.seconds,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final preset in CountdownLength.presets) ...[
          if (preset != CountdownLength.presets.first) const SizedBox(width: 8),
          SelectPill(
            label: l.countdownSeconds(preset),
            compact: true,
            selected: seconds == preset,
            onTap: () => onChanged(preset),
          ),
        ],
      ],
    );
  }
}

/// 大きな時間の左右に置く −10秒・＋10秒 の丸いボタン
class CountdownStepButton extends StatelessWidget {
  final bool increase; // true = ＋、false = −
  final int seconds; // いまの長さ
  final ValueChanged<int> onChanged;

  const CountdownStepButton({
    super.key,
    required this.increase,
    required this.seconds,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final next = CountdownLength.clamp(
        seconds + (increase ? CountdownLength.step : -CountdownLength.step));
    final enabled = next != seconds; // 端まで来たら押せない
    return Opacity(
      opacity: enabled ? 1 : 0.35,
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(
            side: BorderSide(color: AppTheme.line, width: 1.5)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: enabled ? () => onChanged(next) : null,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(increase ? Icons.add : Icons.remove,
                size: 22, color: AppTheme.ink),
          ),
        ),
      ),
    );
  }
}
