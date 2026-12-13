import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/voice_countdown.dart';
import '../theme.dart';
import 'select_pill.dart';
import 'setting_tile.dart';

/// 声のカウントダウンのボタン（カウントアップ／カウントダウンの切り替えの横に置く）。
/// 押すと下から「なし・日本語・中文・English」を選ぶ窓が出る。計測タブと練習タブで共通
class VoiceButton extends StatefulWidget {
  const VoiceButton({super.key});

  @override
  State<VoiceButton> createState() => _VoiceButtonState();
}

class _VoiceButtonState extends State<VoiceButton> {
  void _openSheet() {
    final l = AppLocalizations.of(context);
    showSettingSheet(
      context,
      title: l.voiceCountdown,
      builder: (context, setSheetState) {
        void choose(String? lang) {
          VoiceCountdown.setLanguage(lang);
          setSheetState(() {});
          setState(() {});
        }

        final current = VoiceCountdown.language;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SelectPill(
                  label: l.voiceOff,
                  icon: Icons.voice_over_off,
                  selected: current == null,
                  onTap: () => choose(null),
                ),
                for (final lang in VoiceCountdown.languages)
                  SelectPill(
                    label: VoiceCountdown.languageNames[lang]!,
                    selected: current == lang,
                    onTap: () => choose(lang),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            // VOICEVOX の決まりで必要なクレジット（日本語の声）
            const Text(
              VoiceCountdown.japaneseCredit,
              style: TextStyle(fontSize: 11, color: AppTheme.muted),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = VoiceCountdown.language;
    final on = lang != null;
    return Material(
      color: Colors.white,
      shape: const StadiumBorder(
          side: BorderSide(color: AppTheme.line, width: 1.5)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _openSheet,
        child: Container(
          height: 43, // 横のカウントアップ／ダウンの切り替えと同じ高さ
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(on ? Icons.record_voice_over : Icons.voice_over_off,
                  size: 18, color: on ? AppTheme.ink : AppTheme.muted),
              if (on) ...[
                const SizedBox(width: 5),
                Text(
                  VoiceCountdown.languageNames[lang]!,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.bold, height: 1.2),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
