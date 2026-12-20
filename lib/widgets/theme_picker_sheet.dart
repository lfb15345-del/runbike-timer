import 'package:flutter/material.dart';
import '../theme.dart';

/// テーマカラー（5色）を選ぶ小さな丸ボタンとボトムシート
/// ランバイクの車体カラーに合わせて、アプリ全体のアクセント色を1タップで切り替えられる。
class ThemeColorButton extends StatelessWidget {
  const ThemeColorButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeAccent>(
      valueListenable: AppTheme.accent,
      builder: (context, current, _) {
        return Tooltip(
          message: 'Theme color',
          child: InkWell(
            onTap: () => _openPicker(context),
            borderRadius: BorderRadius.circular(999),
            child: Container(
              width: 32,
              height: 32,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.line, width: 1.5),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: current.color,
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: AppTheme.ink.withValues(alpha: 0.2), width: 1),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _openPicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      barrierColor: Colors.black26,
      backgroundColor: AppTheme.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: ValueListenableBuilder<ThemeAccent>(
              valueListenable: AppTheme.accent,
              builder: (context, current, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ドラッグバー
                    Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.line,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Text(
                          'THEME COLOR',
                          style: AppTheme.labelStyle(
                              fontSize: 15, color: AppTheme.muted),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('OK',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.ink)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: ThemeAccent.values.map((accent) {
                        final selected = accent == current;
                        return GestureDetector(
                          onTap: () => AppTheme.setAccent(accent),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: accent.color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected ? AppTheme.ink : AppTheme.line,
                                width: selected ? 3.5 : 1.5,
                              ),
                            ),
                            child: selected
                                ? Icon(Icons.check,
                                    color: accent.onColor, size: 26)
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}
