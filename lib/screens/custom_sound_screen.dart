import 'dart:async';

import 'package:flutter/material.dart';

import '../constants/sound_config.dart';
import '../l10n/app_localizations.dart';
import '../services/app_settings.dart';
import '../services/custom_sound_store.dart';
import '../services/sound_service.dart';
import '../theme.dart';

/// 「自分の音」の設定画面。
/// ① 音のファイルを選ぶ → ② 鳴らして、最後の合図の瞬間に「今！」を押す
/// → ③ 確かめる（合図の瞬間に画面が光る）→ 保存
/// 保存したら true を返して閉じる
class CustomSoundScreen extends StatefulWidget {
  const CustomSoundScreen({super.key});

  @override
  State<CustomSoundScreen> createState() => _CustomSoundScreenState();
}

/// いま何のために音を鳴らしているか
enum _PlayMode { none, tapping, testing }

class _CustomSoundScreenState extends State<CustomSoundScreen> {
  static const int _adjustStepMs = 50; // −/＋ を1回押したときに動く量

  String? _filePath; // 使う音のファイル
  String _name = ''; // 元のファイル名
  int _durationMs = 0; // 音の長さ
  int? _goMs; // 合図（ポーン）の位置。まだ合わせていなければ null
  bool _isNewFile = false; // この画面で選んだばかり（まだ保存していない）か

  _PlayMode _mode = _PlayMode.none;
  int _positionMs = 0; // いま鳴っている位置（進み具合バー用）
  Timer? _ticker;
  bool _flash = false; // 確かめるときの「GO!」の光
  bool _flashedThisRun = false;

  AppLocalizations get l => AppLocalizations.of(context);

  @override
  void initState() {
    super.initState();
    // すでに設定してあれば、その音と位置から始める
    final saved = CustomSoundStore.current;
    if (saved != null) {
      _filePath = saved.filePath;
      _name = CustomSoundStore.currentName;
      _durationMs = CustomSoundStore.currentDurationMs;
      _goMs = saved.offsetMs;
    }
  }

  @override
  void dispose() {
    // 閉じるときは画面を描き直さずに音だけ止める
    _ticker?.cancel();
    SoundService.stopStartSound();
    // 選んだけど保存しなかったファイルは片づける
    if (_isNewFile && _filePath != null) {
      CustomSoundStore.discard(_filePath!);
    }
    super.dispose();
  }

  StartSound get _previewSound => CustomSoundStore.build(
      _filePath!, _goMs ?? 0, _durationMs);

  // ---------------- 操作 ----------------

  Future<void> _pickFile() async {
    _stopSound();
    final picked = await CustomSoundStore.pickFile(onUnreadable: () {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.customSoundUnreadable)));
    });
    if (picked == null || !mounted) return;
    // 前にこの画面で選んで、まだ保存していないファイルは片づける
    if (_isNewFile && _filePath != null) {
      CustomSoundStore.discard(_filePath!);
    }
    // よく使われている大会のスタート音なら、合図の位置を自動で合わせる
    final knownGoMs = CustomSoundStore.knownGoMsFor(picked.durationMs);
    setState(() {
      _filePath = picked.filePath;
      _name = picked.name;
      _durationMs = picked.durationMs;
      _goMs = knownGoMs; // 分からなければ null（「今！」で合わせ直す）
      _isNewFile = true;
    });
    if (knownGoMs != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(l.customSoundAutoFit),
        duration: const Duration(seconds: 5),
      ));
    }
  }

  /// 音を頭から鳴らし、再生位置を見張る
  void _play(_PlayMode mode) {
    if (_filePath == null) return;
    _ticker?.cancel();
    SoundService.playStartSound(_previewSound);
    setState(() {
      _mode = mode;
      _positionMs = 0;
      _flash = false;
      _flashedThisRun = false;
    });
    final startedAt = DateTime.now();
    _ticker = Timer.periodic(const Duration(milliseconds: 15), (_) async {
      final position = await SoundService.startSoundPositionMs();
      if (!mounted || _mode == _PlayMode.none) return;
      final pos = position ?? 0;
      // 確かめるとき: 合図の位置（＋Bluetooth補正）に来たら画面を光らせる
      if (_mode == _PlayMode.testing &&
          !_flashedThisRun &&
          _goMs != null &&
          pos >= _goMs! + AppSettings.bluetoothOffsetMs) {
        _flashedThisRun = true;
        setState(() => _flash = true);
        Future.delayed(const Duration(milliseconds: 450), () {
          if (mounted) setState(() => _flash = false);
        });
      }
      setState(() => _positionMs = pos);
      // 鳴り終わったら止める（位置が取れない機種のため時間でも区切る）
      final elapsed = DateTime.now().difference(startedAt).inMilliseconds;
      if (pos >= _durationMs || elapsed > _durationMs + 1500) _stopSound();
    });
  }

  void _stopSound() {
    _ticker?.cancel();
    _ticker = null;
    SoundService.stopStartSound();
    if (mounted && _mode != _PlayMode.none) {
      setState(() => _mode = _PlayMode.none);
    }
  }

  /// 「今！」: 押した瞬間の再生位置を合図の位置にする。
  /// Bluetoothスピーカーで聞いている場合は、その遅れ（補正値）を引いておく
  /// （計測のときに補正値を足すので、二重に遅れないようにする）
  Future<void> _tapNow() async {
    final position = await SoundService.startSoundPositionMs();
    if (position == null || !mounted) return;
    final goMs = (position - AppSettings.bluetoothOffsetMs)
        .clamp(0, _durationMs)
        .toInt();
    setState(() => _goMs = goMs);
  }

  void _adjust(int deltaMs) {
    if (_goMs == null) return;
    setState(
        () => _goMs = (_goMs! + deltaMs).clamp(0, _durationMs).toInt());
  }

  Future<void> _save() async {
    if (_filePath == null || _goMs == null) return;
    _stopSound();
    await CustomSoundStore.save(
      filePath: _filePath!,
      name: _name,
      goMs: _goMs!,
      durationMs: _durationMs,
    );
    _isNewFile = false; // 保存したので片づけない
    if (mounted) Navigator.of(context).pop(true);
  }

  // ---------------- 画面 ----------------

  @override
  Widget build(BuildContext context) {
    final hasFile = _filePath != null;
    final playing = _mode != _PlayMode.none;
    return Scaffold(
      appBar: AppBar(title: Text(l.customSoundTitle)),
      body: Stack(
        children: [
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                Text(l.customSoundIntro,
                    style: const TextStyle(fontSize: 14, height: 1.5)),
                const SizedBox(height: 20),

                // ① ファイルを選ぶ
                _stepLabel(l.customSoundStep1),
                Row(children: [
                  const Icon(Icons.music_note, size: 20),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(hasFile ? _name : '—',
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  OutlinedButton(
                    onPressed: _pickFile,
                    child: Text(hasFile ? l.customSoundRepick : l.customSoundPick),
                  ),
                ]),
                const SizedBox(height: 20),

                // ② 合図の位置を合わせる
                _stepLabel(l.customSoundStep2),
                Text(l.customSoundStep2Help,
                    style: const TextStyle(fontSize: 13, color: AppTheme.muted)),
                const SizedBox(height: 10),
                Row(children: [
                  FilledButton.icon(
                    onPressed: !hasFile
                        ? null
                        : (playing ? _stopSound : () => _play(_PlayMode.tapping)),
                    icon: Icon(playing ? Icons.stop : Icons.play_arrow),
                    label: Text(playing ? l.customSoundStop : l.customSoundPlay),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 64,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.volt,
                          foregroundColor: AppTheme.ink,
                        ),
                        onPressed: _mode == _PlayMode.tapping ? _tapNow : null,
                        // 字の大きさは Text 側で指定（ボタン側で指定すると日本語フォントが外れる）
                        child: Text(l.customSoundTapNow,
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.w800)),
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 10),
                _progressBar(),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: Text(
                      _goMs == null
                          ? l.customSoundNotSet
                          : l.customSoundGoAt((_goMs! / 1000).toStringAsFixed(2)),
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                  TextButton(
                    onPressed: _goMs == null ? null : () => _adjust(-_adjustStepMs),
                    child: const Text('−0.05'),
                  ),
                  TextButton(
                    onPressed: _goMs == null ? null : () => _adjust(_adjustStepMs),
                    child: const Text('+0.05'),
                  ),
                ]),
                const SizedBox(height: 20),

                // ③ 確かめる
                _stepLabel(l.customSoundStep3),
                Text(l.customSoundTestHelp,
                    style: const TextStyle(fontSize: 13, color: AppTheme.muted)),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: hasFile && _goMs != null
                      ? (playing ? _stopSound : () => _play(_PlayMode.testing))
                      : null,
                  icon: Icon(_mode == _PlayMode.testing
                      ? Icons.stop
                      : Icons.check_circle_outline),
                  label: Text(_mode == _PlayMode.testing
                      ? l.customSoundStop
                      : l.customSoundTest),
                ),
                const SizedBox(height: 28),

                SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: hasFile && _goMs != null ? _save : null,
                    child: Text(l.customSoundSave,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 12),
                Text(l.customSoundPrivacy,
                    style: const TextStyle(fontSize: 12, color: AppTheme.muted)),
              ],
            ),
          ),

          // 確かめるときの「GO!」（合図の瞬間に画面全体が光る）
          if (_flash)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  color: AppTheme.volt.withValues(alpha: 0.9),
                  alignment: Alignment.center,
                  child: Text('GO!',
                      style: AppTheme.timerStyle(fontSize: 120)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _stepLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
      );

  /// 再生の進み具合と、合図の位置の印
  Widget _progressBar() {
    final total = _durationMs > 0 ? _durationMs : 1;
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      return SizedBox(
        height: 18,
        child: Stack(children: [
          Positioned.fill(
            top: 6,
            bottom: 6,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: (_positionMs / total).clamp(0.0, 1.0).toDouble(),
                backgroundColor: AppTheme.line,
                color: AppTheme.ink,
              ),
            ),
          ),
          if (_goMs != null)
            Positioned(
              left: (width * _goMs! / total).clamp(0.0, width - 3).toDouble(),
              top: 0,
              bottom: 0,
              child: Container(width: 3, color: AppTheme.goRed),
            ),
        ]),
      );
    });
  }
}
