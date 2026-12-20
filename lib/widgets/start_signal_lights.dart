import 'package:flutter/material.dart';
import '../theme.dart';

/// スタート音の拍（ピッ・ピッ・ピッ・GO!）を視覚で伝える 3連ランプ＋GOリング
///
/// - 通常のスタート音（基本・決勝・準決勝など）:
///   残り3秒から 1秒ごとに左から 1つずつ点灯する（3→2→1→GO!）。
/// - BMXランダムスタート:
///   タイミングを予測できないことが練習目的なので、ランプは点灯させず待機表示にする。
class StartSignalLights extends StatelessWidget {
  /// 0.0〜1.0 の進み具合（_readyController.value）
  final double progress;

  /// GO までの合計時間（ms）
  final int totalMs;

  /// BMX ランダムスタートかどうか
  final bool isRandom;

  const StartSignalLights({
    super.key,
    required this.progress,
    required this.totalMs,
    this.isRandom = false,
  });

  int get _litCount {
    if (isRandom || totalMs <= 0) return 0;
    final remainingMs = ((1.0 - progress) * totalMs).round();
    if (remainingMs <= 1000) return 3;
    if (remainingMs <= 2000) return 2;
    if (remainingMs <= 3000) return 1;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final lit = _litCount;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++) ...[
          AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < lit
                  ? AppTheme.signal
                  : Colors.white.withValues(alpha: 0.08),
              border: Border.all(
                color: i < lit
                    ? AppTheme.signal
                    : Colors.white.withValues(alpha: 0.28),
                width: 2,
              ),
            ),
          ),
          const SizedBox(width: 14),
        ],
        // 4つ目の大きな GO リング（GO になると画面全体がアクセント色になる）
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.06),
            border: Border.all(
              color: AppTheme.volt.withValues(alpha: 0.55),
              width: 2.5,
            ),
          ),
        ),
      ],
    );
  }
}
