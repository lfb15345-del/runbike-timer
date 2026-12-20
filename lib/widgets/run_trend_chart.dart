import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme.dart';

/// 今日の走行タイムの推移を「速いほど上」の折れ線で見せる軽量ミニグラフ
///
/// - 記録タブ（白背景: dark = false）と、SNSシェアカード（墨色背景: dark = true）の両方で使う。
/// - ベストタイムの点をテーマカラー（AppTheme.volt）で大きく強調する。
class RunTrendChart extends StatelessWidget {
  /// 今日のタイム一覧（古い順、ミリ秒）
  final List<int> timesMs;

  /// 今日のベスト（ミリ秒）
  final int bestMs;

  /// グラフの高さ
  final double height;

  /// 暗い背景（シェアカード）用かどうか
  final bool dark;

  const RunTrendChart({
    super.key,
    required this.timesMs,
    required this.bestMs,
    this.height = 76,
    this.dark = false,
  });

  @override
  Widget build(BuildContext context) {
    if (timesMs.length < 2) return const SizedBox.shrink();
    // 走りが多い日は直近10本だけ見やすく表示
    final visible =
        timesMs.length > 10 ? timesMs.sublist(timesMs.length - 10) : timesMs;
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(
        painter: _RunTrendPainter(
          timesMs: visible,
          bestMs: bestMs,
          dark: dark,
          accentColor: AppTheme.volt,
          deepAccent: AppTheme.deepGreen,
        ),
      ),
    );
  }
}

class _RunTrendPainter extends CustomPainter {
  final List<int> timesMs;
  final int bestMs;
  final bool dark;
  final Color accentColor;
  final Color deepAccent;

  _RunTrendPainter({
    required this.timesMs,
    required this.bestMs,
    required this.dark,
    required this.accentColor,
    required this.deepAccent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (timesMs.length < 2) return;

    const padX = 14.0;
    const padY = 12.0;
    final w = size.width - padX * 2;
    final h = size.height - padY * 2;
    if (w <= 0 || h <= 0) return;

    final minMs = timesMs.reduce(math.min);
    final maxMs = timesMs.reduce(math.max);
    final span = math.max(maxMs - minMs, 100); // 全く同じタイムでも0除算しない

    // 薄い補助ガイド線（白背景のみ）
    if (!dark) {
      final gridPaint = Paint()
        ..color = AppTheme.line.withValues(alpha: 0.7)
        ..strokeWidth = 1;
      for (final frac in [0.0, 0.5, 1.0]) {
        final y = padY + h * frac;
        canvas.drawLine(Offset(padX, y), Offset(size.width - padX, y), gridPaint);
      }
    }

    // 各点の座標（速い＝小さい値ほど上に配置）
    final pts = <Offset>[];
    for (var i = 0; i < timesMs.length; i++) {
      final x = padX + (w * i / (timesMs.length - 1));
      final norm = (timesMs[i] - minMs) / span; // 0 = 最速(上), 1 = 最遅(下)
      final y = padY + h * norm;
      pts.add(Offset(x, y));
    }

    // 折れ線
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].dx, pts[i].dy);
    }
    final linePaint = Paint()
      ..color = dark ? accentColor : AppTheme.ink
      ..strokeWidth = 2.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, linePaint);

    // 各ドット（ベストは大きく強調）
    for (var i = 0; i < pts.length; i++) {
      final isBest = timesMs[i] == bestMs;
      if (isBest) {
        canvas.drawCircle(pts[i], 6.5, Paint()..color = accentColor);
        canvas.drawCircle(
          pts[i],
          6.5,
          Paint()
            ..color = dark ? Colors.white : AppTheme.ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
      } else {
        final dotColor = dark
            ? (i == pts.length - 1 ? Colors.white : Colors.white54)
            : (i == pts.length - 1 ? deepAccent : AppTheme.ink);
        canvas.drawCircle(pts[i], 4.0, Paint()..color = dotColor);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RunTrendPainter old) =>
      old.timesMs != timesMs ||
      old.bestMs != bestMs ||
      old.dark != dark ||
      old.accentColor != accentColor;
}
