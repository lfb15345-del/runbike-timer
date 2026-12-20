import 'dart:async';

import 'package:flutter/material.dart';

import '../services/interval_plan.dart';
import '../theme.dart';

/// インターバル練習の設定画面で使う部品
/// （練習タブのファイルが長くなりすぎないよう、ここに分けている）

/// 丸い −/＋ ボタン。押し続けると数字がどんどん進む
class RepeatIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onTap; // null = 押せない（上限・下限）

  const RepeatIconButton({super.key, required this.icon, required this.onTap});

  @override
  State<RepeatIconButton> createState() => _RepeatIconButtonState();
}

class _RepeatIconButtonState extends State<RepeatIconButton> {
  Timer? _repeat;

  void _startRepeat() {
    _repeat?.cancel();
    // 押し続けている間、少しずつ速く進める
    var ticks = 0;
    _repeat = Timer.periodic(const Duration(milliseconds: 90), (_) {
      ticks++;
      if (widget.onTap == null) return;
      // 最初の0.4秒はゆっくり、そのあとは毎回進める
      if (ticks < 5 && ticks.isOdd) return;
      widget.onTap!();
    });
  }

  void _stopRepeat() {
    _repeat?.cancel();
    _repeat = null;
  }

  @override
  void dispose() {
    _stopRepeat();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Opacity(
      opacity: enabled ? 1 : 0.35,
      child: GestureDetector(
        onLongPressStart: enabled ? (_) => _startRepeat() : null,
        onLongPressEnd: (_) => _stopRepeat(),
        onLongPressCancel: _stopRepeat,
        child: Material(
          color: AppTheme.paper,
          shape: const CircleBorder(side: BorderSide(color: AppTheme.line)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            child: SizedBox(
              width: 36,
              height: 36,
              child: Icon(widget.icon, size: 20, color: AppTheme.ink),
            ),
          ),
        ),
      ),
    );
  }
}

/// 「自分のメニュー」の1本ごとの棒（高さ = 走る秒数、上の数字 = 秒数）。押した本を選ぶ
/// （何本目かは、下の「3本目 走る」に出る）
class RoundBars extends StatelessWidget {
  final IntervalPlan plan;
  final int selectedIndex; // 0から数える
  final ValueChanged<int> onSelect;

  const RoundBars({
    super.key,
    required this.plan,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final maxRun = plan.maxRun;
    return SizedBox(
      height: 56,
      child: LayoutBuilder(builder: (context, box) {
        // 画面の幅に収まるなら均等に並べる。収まらないときだけ横にずらせる
        const gap = 4.0;
        const minWidth = 34.0;
        final fitWidth = (box.maxWidth - gap * (plan.count - 1)) / plan.count;
        final barWidth = fitWidth >= minWidth ? fitWidth.clamp(0, 52).toDouble() : minWidth;
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: plan.count,
          separatorBuilder: (_, _) => const SizedBox(width: gap),
          itemBuilder: (context, i) {
            final selected = i == selectedIndex;
            final ratio = (plan.runs[i] / maxRun).clamp(0.15, 1.0).toDouble();
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onSelect(i),
              child: SizedBox(
                width: barWidth,
                child: Column(
                  children: [
                    Text(
                      '${plan.runs[i]}',
                      style: AppTheme.timerStyle(
                        fontSize: 15,
                        color: selected ? AppTheme.ink : AppTheme.muted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          heightFactor: ratio,
                          widthFactor: 1,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            decoration: BoxDecoration(
                              color: selected ? AppTheme.ink : AppTheme.line,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }
}

/// 練習メニュー全体を1本の帯で見せる（墨色 = 走る / テーマカラー = 休む）
class PlanStrip extends StatelessWidget {
  final IntervalPlan plan;

  const PlanStrip({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    final segments = <Widget>[];
    for (var i = 0; i < plan.count; i++) {
      segments.add(Expanded(
        flex: plan.runs[i],
        child: Container(
          height: 11,
          decoration: BoxDecoration(
            color: AppTheme.ink,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ));
      if (i < plan.count - 1) {
        segments.add(const SizedBox(width: 2));
        segments.add(Expanded(
          flex: plan.rests[i],
          child: Container(
            height: 11,
            decoration: BoxDecoration(
              color: AppTheme.volt,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ));
        segments.add(const SizedBox(width: 2));
      }
    }
    return Row(children: segments);
  }
}
