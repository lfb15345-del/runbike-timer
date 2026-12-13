import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:audioplayers/audioplayers.dart';
import '../constants/sound_config.dart';
import 'web_audio_service.dart';

/// 音声再生の窓口。
/// Web版（Web Audio API）とネイティブ版（audioplayers）の違いを
/// このクラスの中に閉じ込める。画面側は kIsWeb を気にせずここだけ呼べばよい。
class SoundService {
  // ネイティブ版用のプレイヤー（用途別に独立させて同時再生に対応）
  static final AudioPlayer _startPlayer = AudioPlayer();
  static final AudioPlayer _whistlePlayer = AudioPlayer();
  static final AudioPlayer _bgmPlayer = AudioPlayer();
  static final AudioPlayer _tickPlayer = AudioPlayer();
  static final AudioPlayer _refWhistlePlayer = AudioPlayer();
  static final AudioPlayer _beepPlayer = AudioPlayer();
  static final AudioPlayer _voicePlayer = AudioPlayer();
  static const String _refWhistleAsset = 'sounds/ref_whistle.wav';
  static const String _beepAsset = 'sounds/beep.wav';
  static Timer? _metronomeTimer;

  static const String _whistleAsset = 'sounds/whistle.wav';
  static const String _tickAsset = 'sounds/tick.wav';
  // アップテンポBGM: DOVA-SYNDROME「スピードレース」（商用利用OK・クレジット不要）
  static const String _upbeatAsset = 'sounds/upbeat.mp3';

  /// 全スタート音をプリロード（アプリ起動時・画面表示時に呼ぶ）
  static Future<void> preloadStartSounds() async {
    if (kIsWeb) {
      for (final sound in SoundConfig.allFiles) {
        final filename = sound.webFilename;
        if (filename != null) WebAudioService.preloadSound(filename);
      }
    } else {
      for (final sound in SoundConfig.allFiles) {
        final path = sound.assetPath;
        if (path != null) {
          try {
            await _startPlayer.setSource(AssetSource(path));
          } catch (_) {}
        }
      }
      try {
        await _whistlePlayer.setSource(AssetSource(_whistleAsset));
        await _beepPlayer.setSource(AssetSource(_beepAsset));
      } catch (_) {}
    }
  }

  // スタート音・BGMそれぞれの「再生の世代番号」。
  // 再生準備中に停止された古い再生があとから鳴り出すのを防ぐ
  static int _startSoundToken = 0;
  static int _bgmToken = 0;

  // BGMの音量（Web版の volume=0.7 と揃え、スタート音やホイッスルより控えめにする）
  static const double _bgmVolume = 0.7;

  /// スタート音（3,2,1,GO!）を再生。サイレントの場合は何もしない
  /// [fromMs] を指定すると、音声ファイルの途中（先頭から何ミリ秒の位置）から鳴らす
  static void playStartSound(StartSound sound, {int fromMs = 0}) {
    final path = sound.assetPath;
    final filePath = sound.filePath;
    if (path == null && filePath == null) return;
    if (kIsWeb) {
      // Web版は「自分の音」に対応していない（アプリに入っている音だけ）
      if (path == null) return;
      WebAudioService.playSoundBuffer(sound.webFilename!, fromMs: fromMs);
    } else {
      final token = ++_startSoundToken;
      final position = fromMs > 0 ? Duration(milliseconds: fromMs) : null;
      // 「自分の音」はスマホの中のファイル、それ以外はアプリに入っている音
      final Source source =
          filePath != null ? DeviceFileSource(filePath) : AssetSource(path!);
      // 再生中でも鳴らし直せるよう、一度止めてから再生
      _startPlayer.stop().then((_) {
        if (token != _startSoundToken) return; // 準備中に止められていたら鳴らさない
        _startPlayer.play(source, position: position);
      });
    }
  }

  /// いま鳴っているスタート音の再生位置（ミリ秒）。
  /// 「自分の音」の「ポーン」の位置合わせで、押した瞬間の位置を読むのに使う
  static Future<int?> startSoundPositionMs() async {
    if (kIsWeb) return null;
    final position = await _startPlayer.getCurrentPosition();
    return position?.inMilliseconds;
  }

  /// スマホの中の音のファイルの長さ（ミリ秒）。読めないファイルなら null
  static Future<int?> fileDurationMs(String filePath) async {
    if (kIsWeb) return null;
    final player = AudioPlayer();
    try {
      await player.setSource(DeviceFileSource(filePath));
      final duration = await player.getDuration();
      return duration?.inMilliseconds;
    } catch (_) {
      return null;
    } finally {
      await player.dispose();
    }
  }

  /// スタート音を一時停止（練習の一時停止用。続きから再開できる）
  static void pauseStartSound() {
    if (kIsWeb) {
      WebAudioService.pauseSoundBuffer();
    } else {
      _startPlayer.pause();
    }
  }

  /// 一時停止したスタート音を続きから再開
  static void resumeStartSound() {
    if (kIsWeb) {
      WebAudioService.resumeSoundBuffer();
    } else {
      _startPlayer.resume();
    }
  }

  /// スタート音だけを停止
  static void stopStartSound() {
    if (kIsWeb) {
      WebAudioService.stopSoundBuffer();
    } else {
      _startSoundToken++;
      _startPlayer.stop();
    }
  }

  /// ホイッスル音（走行終了の合図）
  static void playWhistle() {
    if (kIsWeb) {
      WebAudioService.playWhistle();
    } else {
      _whistlePlayer.play(AssetSource(_whistleAsset));
    }
  }

  /// 短い「ピッ」（カウントダウンの残り3・2・1秒の合図）
  /// BGMを止めても切れないよう、専用のプレイヤーで鳴らす
  static void playBeep() {
    if (kIsWeb) {
      WebAudioService.playEffect('beep.wav');
    } else {
      _beepPlayer.play(AssetSource(_beepAsset));
    }
  }

  /// 声のカウントダウンの数字を1つ読む（[assetPath] 例: 'voice/ja/10.mp3'）
  /// BGMを止めても切れないよう、専用のプレイヤーで鳴らす
  static void playVoice(String assetPath) {
    if (kIsWeb) {
      // Web版の効果音は assets/sounds/ から読むので、1つ上に戻って voice/ を指す
      WebAudioService.playEffect('../$assetPath');
    } else {
      _voicePlayer.stop().then((_) => _voicePlayer.play(AssetSource(assetPath)));
    }
  }

  /// 声のカウントダウンの音を前もって読み込む（鳴らすときに遅れないように）
  static void preloadVoices(List<String> assetPaths) {
    if (kIsWeb) {
      for (final path in assetPaths) {
        WebAudioService.preloadSound('../$path');
      }
    } else {
      _voicePlayer.audioCache.loadAll(assetPaths).catchError((_) => <Uri>[]);
    }
  }

  /// 審判ホイッスル「ピーーッ」（計測とは無関係にいつでも鳴らせる）
  /// 他の音（BGM・スタート音）は止めずに重ねて鳴らす
  static void playRefereeWhistle() {
    if (kIsWeb) {
      WebAudioService.playEffect('ref_whistle.wav');
    } else {
      // 連打したら頭から鳴らし直す
      _refWhistlePlayer
          .stop()
          .then((_) => _refWhistlePlayer.play(AssetSource(_refWhistleAsset)));
    }
  }

  /// メトロノームBGMを開始
  static void startMetronome(int bpm) {
    stopBgm();
    if (kIsWeb) {
      WebAudioService.startMetronome(bpm);
    } else {
      final intervalMs = (60000 / bpm).round();
      _tickPlayer.play(AssetSource(_tickAsset));
      _metronomeTimer = Timer.periodic(
        Duration(milliseconds: intervalMs),
        (_) => _tickPlayer.play(AssetSource(_tickAsset)),
      );
    }
  }

  /// ネイティブ版: メトロノームを止めてからBGMをループ再生
  /// （準備中の停止と競合しないよう世代番号で保護）
  static void _playBgmLoop(String assetPath) {
    _metronomeTimer?.cancel();
    _metronomeTimer = null;
    _tickPlayer.stop();
    final token = ++_bgmToken;
    _bgmPlayer.stop().then((_) async {
      if (token != _bgmToken) return;
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      if (token != _bgmToken) return;
      await _bgmPlayer.play(AssetSource(assetPath), volume: _bgmVolume);
    });
  }

  /// アップテンポBGMを開始
  static void startUpbeat() {
    if (kIsWeb) {
      stopBgm();
      WebAudioService.startUpbeat();
    } else {
      _playBgmLoop(_upbeatAsset);
    }
  }

  /// BGM（メトロノーム・アップテンポ）だけを停止
  static void stopBgm() {
    if (kIsWeb) {
      WebAudioService.stopMetronome();
      WebAudioService.stopUpbeat();
      WebAudioService.stopBgmLoop();
    } else {
      _bgmToken++;
      _metronomeTimer?.cancel();
      _metronomeTimer = null;
      _bgmPlayer.stop();
      _tickPlayer.stop();
    }
  }

  /// BGMを一時停止（練習の一時停止用。曲は続きから再開できる）
  static void pauseBgm() {
    if (kIsWeb) {
      WebAudioService.stopMetronome();
      WebAudioService.stopUpbeat(); // pause扱い（再生位置は保持される）
    } else {
      _bgmToken++;
      _metronomeTimer?.cancel();
      _metronomeTimer = null;
      _tickPlayer.stop();
      _bgmPlayer.pause();
    }
  }

  /// 一時停止したアップテンポBGMを続きから再開
  static void resumeUpbeat() {
    if (kIsWeb) {
      WebAudioService.resumeUpbeat();
    } else {
      if (_bgmPlayer.state == PlayerState.paused) {
        _bgmPlayer.resume();
      } else {
        startUpbeat();
      }
    }
  }

  /// 計測中BGMをループ再生（走行の疾走感演出用）
  /// [filename] は assets/sounds/ 直下のファイル名（例: 'upbeat.mp3'）
  static void startMeasureBgm(String filename) {
    if (kIsWeb) {
      stopBgm();
      WebAudioService.startBgmLoop(filename);
    } else {
      _playBgmLoop('sounds/$filename');
    }
  }

  /// 全音声を停止（スタート音・BGM・効果音すべて）
  static void stopAll() {
    if (kIsWeb) {
      WebAudioService.stopAll();
    } else {
      _metronomeTimer?.cancel();
      _metronomeTimer = null;
      _startSoundToken++;
      _bgmToken++;
      _startPlayer.stop();
      _whistlePlayer.stop();
      _bgmPlayer.stop();
      _tickPlayer.stop();
      _beepPlayer.stop();
      _voicePlayer.stop();
    }
  }
}
