import 'package:flutter/material.dart';

import '../constants/sound_config.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../screens/custom_sound_screen.dart';
import '../services/custom_sound_store.dart';
import '../theme.dart';
import 'select_pill.dart';

/// スタート音を選ぶボタンの列（計測タブと練習タブで共通）。
/// - 「自分の音」をまだ設定していなければ、押すと設定画面を開く
/// - 「自分の音」を選んでいるときは、下にファイル名と「変更」を出す
class StartSoundPicker extends StatelessWidget {
  /// いま選んでいるスタート音
  final StartSound selected;

  /// 選び直したとき（「自分の音」を保存したときも）に呼ばれる
  final ValueChanged<StartSound> onChanged;

  /// BMX（待ち時間が毎回変わる音）を選択肢に入れるか
  final bool includeBmx;

  /// 「自分の音」以外を選んでいるときの、下のすき間
  final double bottomGap;

  const StartSoundPicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.includeBmx = true,
    this.bottomGap = 12,
  });

  /// 「自分の音」の設定画面を開く。保存したら「自分の音」を選んだ状態にする
  Future<void> _openCustomSound(BuildContext context) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const CustomSoundScreen()),
    );
    final custom = CustomSoundStore.current;
    if (custom != null) onChanged(custom);
  }

  void _onKey(BuildContext context, String key) {
    if (key != SoundConfig.customKey) {
      onChanged(SoundConfig.byKey(key));
      return;
    }
    final custom = CustomSoundStore.current;
    if (custom == null) {
      _openCustomSound(context); // まだ設定していない → 設定画面へ
    } else {
      onChanged(custom);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final sounds = SoundConfig.all
        .where((sound) => includeBmx || sound.key != SoundConfig.bmx.key);
    final isCustom = selected.key == SoundConfig.customKey;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SegmentedPills(
          options: [
            ...sounds.map((sound) =>
                SegmentOption(sound.key, Labels.startSound(l, sound.key))),
            // 「自分の音」（スマホ版だけ。Web版はファイルを鳴らせないので出さない）
            if (CustomSoundStore.isSupported)
              SegmentOption(SoundConfig.customKey, l.soundCustom),
          ],
          selectedKey: selected.key,
          onChanged: (key) => _onKey(context, key),
        ),
        if (isCustom)
          Padding(
            padding: const EdgeInsets.only(left: 8, top: 2),
            child: Row(
              children: [
                const Icon(Icons.music_note, size: 16, color: AppTheme.muted),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    CustomSoundStore.currentName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        const TextStyle(fontSize: 13, color: AppTheme.muted),
                  ),
                ),
                TextButton(
                  onPressed: () => _openCustomSound(context),
                  child: Text(l.customSoundChange),
                ),
              ],
            ),
          )
        else
          SizedBox(height: bottomGap),
      ],
    );
  }
}
