import 'package:flutter/material.dart';

import '../theme.dart';

/// 計測タブと練習タブで共通の「いまの選択を見せる枠」と「下から出る設定の窓」
/// （スタート音・走行中BGMをここで選び直す。画面をスクロールなしの1画面に収めるため）

/// 「スタート音」「走行中BGM」のように、いまの選択を見せて、押すと選び直せる枠
class SettingTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  const SettingTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 7, 6, 7),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.muted),
                    ),
                    const SizedBox(height: 1),
                    Row(
                      children: [
                        Icon(icon, size: 15, color: AppTheme.ink),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.expand_more, color: AppTheme.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// 下から出る小さな設定の窓（スタート音・BGMを選び直す）
Future<void> showSettingSheet(
  BuildContext context, {
  required String title,
  required Widget Function(BuildContext context, StateSetter setSheetState)
      builder,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppTheme.paper,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setSheetState) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              builder(context, setSheetState),
            ],
          ),
        ),
      ),
    ),
  );
}
