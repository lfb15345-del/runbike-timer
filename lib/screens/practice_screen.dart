import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/sound_config.dart';
import '../services/custom_sound_store.dart';
import '../services/sound_service.dart';
import '../services/app_settings.dart';
import '../services/background_keeper.dart';
import '../services/practice_recorder.dart';
import '../services/interval_plan.dart';
import '../services/voice_countdown.dart';
import '../huawei/camera_notice.dart';
import '../china_direct/unlock_dialog.dart';
import '../widgets/bt_offset_control.dart';
import '../widgets/camera_wipe.dart';
import '../widgets/countdown_setting.dart';
import '../widgets/interval_setup.dart';
import '../widgets/setting_tile.dart';
import '../widgets/select_pill.dart';
import '../widgets/start_sound_picker.dart';
import '../widgets/timer_text.dart';
import '../widgets/voice_picker.dart';
import '../theme.dart';
import '../l10n/app_language.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import 'measure_screen.dart';

/// インターバル練習の状態
enum PracticePhase { idle, countdown, sprint, rest, finished }

/// インターバル練習タブ（タバタ風）
class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});

  /// 他の画面からチェック用（練習中かどうか）
  static bool isRunning = false;

  /// 録画スイッチがONか（録画しながらの練習中はタブ切替を止めるため）
  static bool isRecordingOn = false;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  // --- 録画（走る区間ごとに1本ずつ。ネイティブ版のみ） ---
  bool _isRecordingEnabled = false;
  final PracticeRecorder _recorder = PracticeRecorder();

  // --- 練習メニュー ---
  // 「いつも同じ」と「自分のメニュー」をそれぞれ覚えておき、選んでいる方で練習する
  static const _keyMenuMine = 'practice_menu_mine';
  static const _keySamePlan = 'practice_plan_same';
  static const _keyMyPlan = 'practice_plan_mine';
  bool _isMyMenu = false;
  IntervalPlan _samePlan = IntervalPlan.same(20, 40, 8);
  IntervalPlan _myPlan = IntervalPlan.buildUp();
  int _selectedRound = 0; // 「自分のメニュー」でいま選んでいる本（0から数える）

  /// いま使う練習メニュー
  IntervalPlan get _plan => _isMyMenu ? _myPlan : _samePlan;
  int get _totalRounds => _plan.count;

  /// いま走っている本の、走る秒数・休む秒数
  int get _sprintSec => _plan.runOf(_currentRound);
  int get _restSec => _plan.restOf(_currentRound);

  // --- BGM設定 ---
  // デフォルトはアップテンポBGM（走行中の盛り上げと、沈黙を感じさせないため）
  String _bgmType = 'upbeat'; // none, metronome, upbeat
  int _metronomeBpm = 180;

  // 選んだスタート音・BGMを覚えておく場所（アプリを開き直しても同じ音にする）
  static const _keyStartSound = 'practice_start_sound';
  static const _keyBgm = 'practice_bgm';
  static const _keyMetronomeBpm = 'practice_metronome_bpm';
  static const _bgmTypes = ['none', 'metronome', 'upbeat'];

  // --- 状態管理 ---
  PracticePhase _phase = PracticePhase.idle;

  // スタートの世代番号（連打や「中止→即再スタート」で古い処理が生き残るのを防ぐ）
  int _startGeneration = 0;

  // 一時停止中かどうか（走行中・休憩中のみ一時停止できる）
  bool _isPaused = false;
  int _currentRound = 1;
  int _remainingMs = 0;
  Timer? _timer;

  // --- 数字の出し方（カウントダウン = 残り時間 / カウントアップ = 経過時間）。前回の選択を覚える ---
  static const _keyCountUp = 'practice_count_up';
  bool _isCountUp = false;

  // --- スタート音（最初は「基本」。「自分の音」も選べる。定義は SoundConfig に一元化） ---
  StartSound _selectedSound = SoundConfig.basic;

  /// 実際に鳴らすスタート音（「自分の音」は、いま保存されている最新のファイルを使う）
  StartSound get _startSound => CustomSoundStore.resolve(_selectedSound);

  // --- 音とタイマーの連動 ---
  // 音を鳴らすタイミングは、すべて「タイマーの残り時間」を見て決める。
  // （以前は「◯秒後に鳴らす」という予約方式だったため、一時停止すると
  //   予約だけが先に進んでしまい、音とタイマーがずれていた）

  /// 走り出してからBGMを鳴らし始めるまでの待ち時間
  /// （スタート音の最後の一音の余韻が消えるのを待つ。定義は SoundConfig に一元化）
  int get _bgmDelayMs => _startSound.bgmDelayMs;

  /// この走行区間でBGMを鳴らし始めたか
  bool _bgmStarted = false;

  /// この休憩で「次のラウンドのスタート音」を鳴らし始めたか
  bool _startCueFired = false;

  /// 一時停止でスタート音を途中で止めているか（再開時に続きから鳴らす）
  bool _startSoundHeld = false;

  /// スタート音を鳴らし始めてからGO!までの時間（BT補正込み）
  int get _startLeadMs => _startSound.offsetMs + AppSettings.bluetoothOffsetMs;

  // --- アニメーション ---
  // ラスト3秒で、1秒ごとに数字を「トン」と弾ませる
  late final AnimationController _beatController;
  late final Animation<double> _beatScale;
  int _lastBeatSec = -1;

  // 最初のカウントダウン（READY）の進み具合バー
  late final AnimationController _readyController;
  DateTime? _countdownStartTime; // カウントダウンを始めた時刻
  int _countdownTotalMs = 0; // GO!までの長さ

  /// 画面の文字（端末の言語に合わせた翻訳）
  AppLocalizations get l => AppLocalizations.of(context);

  @override
  void initState() {
    super.initState();
    _beatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      value: 1, // 止まっているときは等倍
    );
    _beatScale = Tween<double>(begin: 1.07, end: 1.0).animate(
      CurvedAnimation(parent: _beatController, curve: Curves.easeOutCubic),
    );
    _readyController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );
    SoundService.preloadStartSounds();
    WidgetsBinding.instance.addObserver(this);
    _recorder.addListener(_onRecorderChanged);
    AppSettings.currentTab.addListener(_onTabChanged);
    // 「自分の音」を設定済みなら読み込んでから、前回選んだスタート音・BGMに戻す
    CustomSoundStore.load().then((_) => _loadSoundChoice());
    _loadSettings();
  }

  /// 前回選んだスタート音・BGM（「自分の音」を読み込んだあとに呼ぶ）
  Future<void> _loadSoundChoice() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      final sound = CustomSoundStore.restore(prefs.getString(_keyStartSound));
      // 練習タブには BMX が無いので、万一入っていたら基本音にする
      _selectedSound =
          sound.key == SoundConfig.bmx.key ? SoundConfig.basic : sound;
      final bgm = prefs.getString(_keyBgm);
      if (_bgmTypes.contains(bgm)) _bgmType = bgm!;
      final bpm = prefs.getInt(_keyMetronomeBpm);
      if (bpm != null) _metronomeBpm = bpm.clamp(150, 300).toInt();
    });
  }

  /// 選んだスタート音・BGMを、次に開いたときのために覚えておく
  void _saveSoundChoice() {
    SharedPreferences.getInstance().then((prefs) {
      prefs.setString(_keyStartSound, _selectedSound.key);
      prefs.setString(_keyBgm, _bgmType);
      prefs.setInt(_keyMetronomeBpm, _metronomeBpm);
    });
  }

  /// 前回の設定（カウントアップ／ダウン、練習メニュー）を読み込む
  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _isCountUp = prefs.getBool(_keyCountUp) ?? false;
      _isMyMenu = prefs.getBool(_keyMenuMine) ?? false;
      _samePlan = IntervalPlan.load(prefs, _keySamePlan) ?? _samePlan;
      _myPlan = IntervalPlan.load(prefs, _keyMyPlan) ?? _myPlan;
    });
  }

  /// 練習メニューを覚えておく
  void _savePlans() {
    SharedPreferences.getInstance().then((prefs) {
      prefs.setBool(_keyMenuMine, _isMyMenu);
      _samePlan.save(prefs, _keySamePlan);
      _myPlan.save(prefs, _keyMyPlan);
    });
  }

  /// 「いつも同じ」⇔「自分のメニュー」
  void _setMyMenu(bool value) {
    setState(() {
      _isMyMenu = value;
      _selectedRound = _selectedRound.clamp(0, _myPlan.count - 1).toInt();
    });
    _savePlans();
  }

  /// 走る秒数を変える（自分のメニューは選んでいる本だけ、いつも同じは全部）
  void _changeRun(int delta) {
    setState(() {
      if (_isMyMenu) {
        _myPlan.setRound(_selectedRound,
            run: _myPlan.runs[_selectedRound] + delta);
      } else {
        _samePlan = IntervalPlan.same(
            IntervalPlan.clampSec(_samePlan.runs.first + delta),
            _samePlan.rests.first,
            _samePlan.count);
      }
    });
    _savePlans();
  }

  /// 休む秒数を変える
  void _changeRest(int delta) {
    setState(() {
      if (_isMyMenu) {
        _myPlan.setRound(_selectedRound,
            rest: _myPlan.rests[_selectedRound] + delta);
      } else {
        _samePlan = IntervalPlan.same(
            _samePlan.runs.first,
            IntervalPlan.clampSec(_samePlan.rests.first + delta),
            _samePlan.count);
      }
    });
    _savePlans();
  }

  /// 本数を変える
  void _changeCount(int delta) {
    setState(() {
      if (_isMyMenu) {
        _myPlan.setCount(_myPlan.count + delta);
        // 増やしたら新しい本を選ぶ（続けて秒数を変えやすい）。減らしたら最後の本へ
        _selectedRound = delta > 0
            ? _myPlan.count - 1
            : _selectedRound.clamp(0, _myPlan.count - 1).toInt();
      } else {
        final count = (_samePlan.count + delta)
            .clamp(IntervalPlan.minRounds, IntervalPlan.maxRounds)
            .toInt();
        _samePlan = IntervalPlan.same(
            _samePlan.runs.first, _samePlan.rests.first, count);
      }
    });
    _savePlans();
  }

  /// カウントアップ／カウントダウンを切り替えて覚えておく
  void _setCountUp(bool value) {
    setState(() => _isCountUp = value);
    SharedPreferences.getInstance()
        .then((prefs) => prefs.setBool(_keyCountUp, value));
  }

  @override
  void dispose() {
    _timer?.cancel();
    SoundService.stopAll();
    WidgetsBinding.instance.removeObserver(this);
    AppSettings.currentTab.removeListener(_onTabChanged);
    _recorder.removeListener(_onRecorderChanged);
    _recorder.dispose();
    _beatController.dispose();
    _readyController.dispose();
    super.dispose();
  }

  // ========================================
  //  録画（ネイティブ版のみ）
  // ========================================

  void _onRecorderChanged() {
    if (mounted) setState(() {});
  }

  /// 録画スイッチのON/OFF（ONの間はカメラ映像の小窓が出る）
  Future<void> _toggleRecording(bool value) async {
    // 華為版だけ: カメラの許可を求める前に使い道を説明（断られたらOFFのまま）
    if (value && !await CameraNotice.confirm(context)) return;
    if (!mounted) return;
    PracticeScreen.isRecordingOn = value;
    setState(() => _isRecordingEnabled = value);
    if (value) {
      _recorder.open();
    } else {
      _recorder.close();
    }
  }

  /// 練習タブを離れたらカメラを手放し、戻ってきたら付け直す
  /// （計測タブも同じカメラを使うため、同時に持たないようにする）
  void _onTabChanged() {
    // 別のタブから戻ってきたとき、READYのバーを実際の経過時間に合わせ直す
    // （隠れている間はバーのアニメーションが止まるため）
    if (AppSettings.currentTab.value == 1 &&
        _phase == PracticePhase.countdown &&
        _countdownStartTime != null &&
        _countdownTotalMs > 0) {
      final elapsedMs =
          DateTime.now().difference(_countdownStartTime!).inMilliseconds;
      _readyController.forward(
          from: (elapsedMs / _countdownTotalMs).clamp(0.0, 1.0).toDouble());
    }
    if (!_isRecordingEnabled) return;
    if (AppSettings.currentTab.value == 1) {
      _recorder.open();
    } else {
      _recorder.close();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 練習中に別のアプリを開いても、止めずにそのまま進める（Android は BackgroundKeeper が動かし続ける）。
    // 万一スマホ側に止められてしまった場合は、タイマー側（_startCountdownTimer）が
    // それに気づいて「一時停止」にする

    if (!_isRecordingEnabled) return;
    // 「paused」= ホームに戻った等。カメラ許可ダイアログ表示中（inactive）では閉じない
    if (state == AppLifecycleState.paused) {
      _recorder.close();
    } else if (state == AppLifecycleState.resumed &&
        AppSettings.currentTab.value == 1) {
      _recorder.open();
    }
  }

  /// 練習終了・中止のあとに、保存した動画の本数を知らせる
  Future<void> _reportSavedClips() async {
    if (!_isRecordingEnabled) return;
    await _recorder.waitIdle();
    if (!mounted) return;
    final String? msg;
    if (_recorder.accessDenied) {
      msg = l.photoAccessDenied(l.appTitle);
    } else if (_recorder.savedCount > 0) {
      msg = l.practiceVideosSaved(
          _recorder.savedCount, AppLanguage.albumName);
    } else {
      msg = null;
    }
    if (msg == null) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      duration: Duration(seconds: _recorder.accessDenied ? 8 : 4),
    ));
  }

  /// 合計時間（最後の走りのあとは休憩なしで終わる）
  String get _totalTimeDisplay {
    final totalSec = _plan.totalSec;
    final hour = totalSec ~/ 3600;
    final min = (totalSec % 3600) ~/ 60;
    final sec = totalSec % 60;
    final ss = sec.toString().padLeft(2, '0');
    if (hour > 0) return '$hour:${min.toString().padLeft(2, '0')}:$ss';
    return '$min:$ss';
  }

  /// 経過した秒数を表示用に変換（カウントアップのとき。例: 3.4）
  String _formatElapsed(int ms) {
    final sec = ms / 1000;
    return sec.toStringAsFixed(1);
  }

  // ========================================
  //  スタート・フェーズ制御
  // ========================================

  Future<void> _onStart() async {
    // 連打防止: 待機中でなければ受け付けない（画面が切り替わる前の2度押し対策）
    if (_phase != PracticePhase.idle) return;
    // 計測タブが動いている間は始めない（音が重なって両方おかしくなるため）
    if (MeasureScreen.isRunning) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(l.measureRunningStopFirst),
        duration: const Duration(seconds: 2),
      ));
      return;
    }
    // 中国直接配布版のみ: 無料体験回数の確認（10回超えで解除コード入力）
    if (!await ensureCanStartRun(context)) return;
    if (!mounted) return;
    final generation = ++_startGeneration;

    // スタート音のオフセット + BT補正 後にGO!
    final totalOffset = _startLeadMs;

    setState(() {
      _phase = PracticePhase.countdown;
      _currentRound = 1;
      _isPaused = false;
      _bgmStarted = false;
      _startCueFired = false;
      _startSoundHeld = false;
      PracticeScreen.isRunning = true;
    });
    if (_isRecordingEnabled) _recorder.resetCount();
    // 別のアプリを開いても止まらないようにする
    BackgroundKeeper.start(l.appTitle, l.bgNotificationText);

    // READYの進み具合バーを、GO!までの時間ぴったりで動かす
    _countdownStartTime = DateTime.now();
    _countdownTotalMs = totalOffset;
    _readyController.duration =
        Duration(milliseconds: math.max(totalOffset, 1));
    _readyController.forward(from: 0);

    final playStartTime = DateTime.now();
    SoundService.playStartSound(_startSound);

    final measureStart =
        playStartTime.add(Duration(milliseconds: totalOffset));

    final waitMs = measureStart.difference(DateTime.now()).inMilliseconds;
    if (waitMs > 0) {
      await Future.delayed(Duration(milliseconds: waitMs));
    }
    // 待っている間に中止・再スタートされていたら、この古い処理は破棄する
    if (!mounted ||
        generation != _startGeneration ||
        _phase != PracticePhase.countdown) {
      return;
    }
    _startSprint();
  }

  // ========================================
  //  BGM・スタート音（タイマーに連動）
  // ========================================

  /// BGMを最初から鳴らす
  void _startBgm() {
    if (_bgmType == 'metronome') {
      SoundService.startMetronome(_metronomeBpm);
    } else if (_bgmType == 'upbeat') {
      SoundService.startUpbeat();
    }
  }

  /// タイマーの残り時間を見て、鳴らすべき音を鳴らす（タイマーが進むたびに呼ばれる）
  /// 一時停止中はタイマーが止まる = ここも呼ばれないので、音が勝手に先へ進まない
  void _syncSoundsToTimer(int remainingMs) {
    if (_phase == PracticePhase.sprint) {
      // 走り出して2秒たったらBGM開始（スタート音の余韻が消えてから）
      final elapsedMs = _sprintSec * 1000 - remainingMs;
      if (!_bgmStarted && elapsedMs >= _bgmDelayMs) {
        _bgmStarted = true;
        _startBgm();
      }
    } else if (_phase == PracticePhase.rest) {
      // 休憩の残りが「スタート音の長さ」になったら、次のラウンドのスタート音を鳴らす
      // → 休憩が0秒になる瞬間と、音声のGO!がぴったり重なる
      if (!_startCueFired &&
          _currentRound < _totalRounds &&
          remainingMs <= _startLeadMs) {
        _startCueFired = true;
        // 休憩がスタート音より短い設定のときは、音声を途中から鳴らしてGO!を合わせる
        final lateMs = _startLeadMs - remainingMs;
        SoundService.playStartSound(
          _startSound,
          fromMs: lateMs > 150 ? lateMs : 0,
        );
      }
    }
  }

  /// ラスト3秒は、1秒ごとに数字を弾ませて手にも軽く振動を返す。
  /// 声のカウントダウンを使うときは、数字が変わるたびに声で読む
  /// （区間が始まった瞬間と、休憩中にスタート音が鳴り始めてからは読まない＝音がかぶるので）
  void _beatOnLastSeconds(int remainingMs) {
    final wholeSec = wholeSecondsLeft(remainingMs); // 画面の表示と同じ数え方
    if (wholeSec == _lastBeatSec) return;
    final isFirst = _lastBeatSec == -1;
    _lastBeatSec = wholeSec;
    final startSoundPlaying = _phase == PracticePhase.rest && _startCueFired;
    if (!isFirst && !_isCountUp && !startSoundPlaying) {
      VoiceCountdown.say(wholeSec);
    }
    if (wholeSec <= 3) {
      _beatController.forward(from: 0);
      HapticFeedback.selectionClick();
    }
  }

  void _startSprint() {
    HapticFeedback.heavyImpact();
    setState(() {
      _phase = PracticePhase.sprint;
      _remainingMs = _sprintSec * 1000;
      _bgmStarted = false;
      _startCueFired = false;
      _startSoundHeld = false;
      _lastBeatSec = -1;
    });
    // GO!と同時にこの区間の録画を開始
    if (_isRecordingEnabled) _recorder.start();
    // BGMは _syncSoundsToTimer が「走り出して2秒後」に鳴らす
    _startCountdownTimer();
  }

  void _startRest() {
    // 走る区間が終わったので録画を止めて保存（休憩中は録らない）
    if (_isRecordingEnabled) _recorder.stop();
    // BGM停止 → 終了の合図音
    SoundService.stopBgm();
    SoundService.playWhistle();
    HapticFeedback.mediumImpact();

    setState(() {
      _phase = PracticePhase.rest;
      _remainingMs = _restSec * 1000;
      _startCueFired = false;
      _startSoundHeld = false;
      _lastBeatSec = -1;
    });
    // 次のラウンドのスタート音は _syncSoundsToTimer が残り時間を見て鳴らす
    _startCountdownTimer();
  }

  /// 現在の残り時間からタイマーを動かす（開始・再開の両方で使う）
  void _startCountdownTimer() {
    _timer?.cancel();
    final startTime = DateTime.now();
    final initialRemaining = _remainingMs;
    var lastTickTime = startTime;

    _timer = Timer.periodic(const Duration(milliseconds: 20), (_) {
      final now = DateTime.now();
      // 3秒以上タイマーが動けなかった = 裏に回っている間にスマホに止められていた。
      // そのまま続けると音とタイマーがずれるので、止められた時点の残り時間で一時停止にする
      if (now.difference(lastTickTime).inMilliseconds > 3000) {
        _onPause();
        return;
      }
      lastTickTime = now;
      final elapsed = now.difference(startTime).inMilliseconds;
      final remaining = initialRemaining - elapsed;

      if (remaining <= 0) {
        _timer?.cancel();
        _onPhaseTimeUp();
        return;
      }
      _syncSoundsToTimer(remaining);
      _beatOnLastSeconds(remaining);
      setState(() => _remainingMs = remaining);
    });
  }

  /// 走る区間・休憩区間の時間が0になったとき
  void _onPhaseTimeUp() {
    if (_phase == PracticePhase.sprint) {
      // 最後のスプリント後は休憩なしで即終了（締まる終わり方）
      if (_currentRound >= _totalRounds) {
        _onFinished();
      } else {
        _startRest();
      }
    } else if (_phase == PracticePhase.rest) {
      // 休憩後は必ず次のラウンドへ
      setState(() => _currentRound++);
      _startSprint();
    }
  }

  void _onFinished() {
    _timer?.cancel();
    if (_isRecordingEnabled) {
      _recorder.stop();
      _reportSavedClips();
    }
    SoundService.stopBgm();
    SoundService.playWhistle();
    HapticFeedback.heavyImpact();
    BackgroundKeeper.stop();
    setState(() {
      _phase = PracticePhase.finished;
      _remainingMs = 0;
      _isPaused = false;
      PracticeScreen.isRunning = false;
    });
  }

  void _onCancel() {
    _startGeneration++; // 待機中の古いスタート処理を無効にする
    _timer?.cancel();
    _readyController.stop();
    // 走行中に中止した場合も、そこまでの動画は保存する
    if (_isRecordingEnabled) {
      _recorder.stop();
      _reportSavedClips();
    }
    SoundService.stopAll(); // スタート音・BGM含め全停止
    BackgroundKeeper.stop();
    setState(() {
      _phase = PracticePhase.idle;
      _currentRound = 1;
      _remainingMs = 0;
      _isPaused = false;
      _bgmStarted = false;
      _startCueFired = false;
      _startSoundHeld = false;
      PracticeScreen.isRunning = false;
    });
  }

  void _onReset() {
    setState(() {
      _phase = PracticePhase.idle;
      _currentRound = 1;
      _remainingMs = 0;
      _isPaused = false;
      PracticeScreen.isRunning = false;
    });
  }

  /// 一時停止（走行中・休憩中のみ）: タイマーと音をまとめて止めて現状維持
  void _onPause() {
    if (_phase != PracticePhase.sprint && _phase != PracticePhase.rest) return;
    if (_isPaused) return;
    _timer?.cancel();
    SoundService.pauseBgm();
    if (_phase == PracticePhase.rest && _startCueFired) {
      // 次のラウンドのスタート音が鳴っている最中 → 音も一緒に止めておく
      SoundService.pauseStartSound();
      _startSoundHeld = true;
    } else if (_phase == PracticePhase.sprint) {
      // GO!直後に残っているスタート音の余韻は止める（再開時には鳴らさない）
      SoundService.stopStartSound();
    }
    // 走行中に一時停止したら録画も止めて保存（再開後は次の走りから録る）
    if (_isRecordingEnabled && _phase == PracticePhase.sprint) {
      _recorder.stop();
    }
    setState(() => _isPaused = true);
  }

  /// 一時停止からの再開: 残り時間の続きから、タイマーと音を同時に再開
  void _onResume() {
    if (!_isPaused) return;
    setState(() => _isPaused = false);
    if (_phase == PracticePhase.sprint && _bgmStarted) {
      // すでに鳴り始めていたBGMを再開
      // （まだ鳴っていなかった場合は、タイマーが2秒地点に来たとき自動で鳴る）
      if (_bgmType == 'metronome') {
        SoundService.startMetronome(_metronomeBpm);
      } else if (_bgmType == 'upbeat') {
        SoundService.resumeUpbeat(); // 曲の続きから
      }
    }
    if (_startSoundHeld) {
      // 止めておいたスタート音を続きから（タイマーと同時に再開するのでGO!がずれない）
      _startSoundHeld = false;
      SoundService.resumeStartSound();
    }
    _startCountdownTimer(); // 現在の残り時間から再開
  }

  // ========================================
  //  画面の色（状態ごとに背景色を丸ごと切り替える）
  // ========================================

  bool get _isLastSeconds =>
      (_phase == PracticePhase.sprint || _phase == PracticePhase.rest) &&
      _remainingMs <= 3000;

  /// 背景色: 走る=黄緑 / 走るラスト3秒=オレンジ / 休む・READY=墨色 / 設定・終了=紙色
  Color get _backgroundColor {
    switch (_phase) {
      case PracticePhase.countdown:
      case PracticePhase.rest:
        return AppTheme.ink;
      case PracticePhase.sprint:
        return _isLastSeconds ? AppTheme.signal : AppTheme.volt;
      case PracticePhase.idle:
      case PracticePhase.finished:
        return AppTheme.paper;
    }
  }

  /// 文字色（背景の反対色）
  Color get _foregroundColor {
    final onDark = _phase == PracticePhase.countdown ||
        _phase == PracticePhase.rest;
    return onDark ? AppTheme.paper : AppTheme.ink;
  }

  // ========================================
  //  UI
  // ========================================

  @override
  Widget build(BuildContext context) {
    Theme.of(context); // テーマカラー切替時に即座に再描画する
    final isIdle = _phase == PracticePhase.idle;

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        width: double.infinity,
        height: double.infinity,
        color: _backgroundColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(child: isIdle ? _buildSetup() : _buildRunning()),
            // カメラ映像の小窓（録画ON時のみ。録画中は赤枠になる）
            if (!kIsWeb && _isRecordingEnabled && _recorder.isReady)
              CameraWipe(
                controller: _recorder.controller!,
                isRecording: _recorder.isRecording,
                zoom: _recorder.zoom,
                onZoomRequest: _recorder.setZoom,
                onSwitchCamera: _recorder.switchCamera,
              ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------
  //  設定画面（スタート前）
  // ----------------------------------------

  Widget _buildSetup() {
    final mine = _isMyMenu;
    // 「自分のメニュー」では選んでいる本の秒数、「いつも同じ」では全部共通の秒数を出す
    final round = mine ? _selectedRound : 0;
    final runSec = _plan.runs[round];
    final restSec = _plan.rests[round];
    // 最後の本のあとは休まないので、「休む」は変えられない
    final restUnused = mine && round == _plan.count - 1;
    final step = IntervalPlan.stepSec;

    return Column(
      children: [
        Expanded(
          // ふつうは1画面に収まる。文字を大きくしているときだけスクロールできる
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 見出し + 合計時間
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(l.intervalPractice,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              height: 1.2)),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(l.total,
                            style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.muted)),
                        Text(_totalTimeDisplay,
                            style: AppTheme.timerStyle(fontSize: 28)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // いつも同じ / 自分のメニュー
                SegmentedPills(
                  compact: true,
                  options: [
                    SegmentOption('same', l.planSame, icon: Icons.drag_handle),
                    SegmentOption('mine', l.planMine,
                        icon: Icons.trending_up),
                  ],
                  selectedKey: mine ? 'mine' : 'same',
                  onChanged: (key) => _setMyMenu(key == 'mine'),
                ),
                const SizedBox(height: 8),

                // 自分のメニュー: 1本ごとの棒（押した本の秒数を下で変える）
                if (mine) ...[
                  RoundBars(
                    plan: _myPlan,
                    selectedIndex: _selectedRound,
                    onSelect: (i) => setState(() => _selectedRound = i),
                  ),
                  const SizedBox(height: 8),
                ],

                // 走る・休む・回数
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.line),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _stepper(
                          mine ? '${l.roundNth(round + 1)} ${l.ride}' : l.ride,
                          '$runSec',
                          l.unitSec,
                          onMinus: runSec > IntervalPlan.minSec
                              ? () => _changeRun(-step)
                              : null,
                          onPlus: runSec < IntervalPlan.maxSec
                              ? () => _changeRun(step)
                              : null,
                        ),
                      ),
                      Container(width: 1, height: 72, color: AppTheme.line),
                      Expanded(
                        child: _stepper(
                          l.rest,
                          restUnused ? '–' : '$restSec',
                          restUnused ? '' : l.unitSec,
                          onMinus: !restUnused && restSec > IntervalPlan.minSec
                              ? () => _changeRest(-step)
                              : null,
                          onPlus: !restUnused && restSec < IntervalPlan.maxSec
                              ? () => _changeRest(step)
                              : null,
                        ),
                      ),
                      Container(width: 1, height: 72, color: AppTheme.line),
                      Expanded(
                        child: _stepper(
                          l.rounds,
                          '${_plan.count}',
                          l.unitTimes,
                          onMinus: _plan.count > IntervalPlan.minRounds
                              ? () => _changeCount(-1)
                              : null,
                          onPlus: _plan.count < IntervalPlan.maxRounds
                              ? () => _changeCount(1)
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),

                // 練習メニューの帯（黒 = 走る / グレー = 休む）。自分のメニューは上の棒で見える
                if (!mine) ...[
                  const SizedBox(height: 10),
                  PlanStrip(plan: _samePlan),
                ],
                const SizedBox(height: 12),

                // 数字の出し方（計測タブと同じ切り替え）。カウントダウンのときは横に声のボタン
                Row(
                  children: [
                    Expanded(
                      child: SegmentedPills(
                        compact: true,
                        options: [
                          SegmentOption('up', l.timerCountUp,
                              icon: Icons.arrow_upward),
                          SegmentOption('down', l.timerCountDown,
                              icon: Icons.arrow_downward),
                        ],
                        selectedKey: _isCountUp ? 'up' : 'down',
                        onChanged: (key) => _setCountUp(key == 'up'),
                      ),
                    ),
                    if (!_isCountUp) ...[
                      const SizedBox(width: 8),
                      const VoiceButton(),
                    ],
                  ],
                ),
                const SizedBox(height: 12),

                // スタート音・走行中BGM（押すと下から選び直す窓が出る）
                Row(
                  children: [
                    Expanded(
                      child: SettingTile(
                        label: l.startSound,
                        value: _startSoundLabel,
                        icon: Icons.campaign,
                        onTap: _openStartSoundSheet,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SettingTile(
                        label: l.runBgm,
                        value: _bgmLabel,
                        icon: _bgmType == 'none'
                            ? Icons.volume_off
                            : Icons.music_note,
                        onTap: _openBgmSheet,
                      ),
                    ),
                  ],
                ),

                // 録画（走る区間ごとに1本ずつ写真アプリへ。Web版は非対応）
                if (!kIsWeb) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const SizedBox(width: 4),
                      const Icon(Icons.videocam, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(l.recordEachRide,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w600)),
                      ),
                      Switch(
                        value: _isRecordingEnabled,
                        onChanged: _toggleRecording,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const TrialStatusBanner(),
              _bigButton(
                label: 'START',
                background: AppTheme.ink,
                foreground: AppTheme.volt,
                onTap: _onStart,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// スタート音の枠に出す名前
  String get _startSoundLabel => _selectedSound.key == SoundConfig.customKey
      ? l.soundCustom
      : Labels.startSound(l, _selectedSound.key);

  /// 走行中BGMの枠に出す名前
  String get _bgmLabel {
    switch (_bgmType) {
      case 'none':
        return l.bgmOff;
      case 'metronome':
        return '${l.bgmMetronome} $_metronomeBpm';
      default:
        return l.bgmUpbeat;
    }
  }

  /// スタート音を選び直す窓（BT補正もここ。音のずれ直しなので）
  void _openStartSoundSheet() {
    showSettingSheet(
      context,
      title: l.startSound,
      builder: (context, setSheetState) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StartSoundPicker(
            selected: _selectedSound,
            includeBmx: false,
            onChanged: (sound) {
              if (mounted) setState(() => _selectedSound = sound);
              _saveSoundChoice();
              setSheetState(() {});
            },
          ),
          BtOffsetControl(onChanged: () {
            if (mounted) setState(() {});
            setSheetState(() {});
          }),
        ],
      ),
    );
  }

  /// 走行中BGMを選び直す窓
  void _openBgmSheet() {
    showSettingSheet(
      context,
      title: l.runBgm,
      builder: (context, setSheetState) {
        void update(VoidCallback change) {
          if (mounted) setState(change);
          _saveSoundChoice();
          setSheetState(() {});
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SegmentedPills(
              options: [
                SegmentOption('none', l.bgmOff, icon: Icons.volume_off),
                SegmentOption('metronome', l.bgmMetronome,
                    icon: Icons.music_note),
                SegmentOption('upbeat', l.bgmUpbeat, icon: Icons.audiotrack),
              ],
              selectedKey: _bgmType,
              onChanged: (key) => update(() => _bgmType = key),
            ),
            // メトロノームの速さ
            if (_bgmType == 'metronome')
              Row(
                children: [
                  Text('BPM',
                      style: AppTheme.labelStyle(
                          fontSize: 14, color: AppTheme.muted)),
                  Expanded(
                    child: Slider(
                      value: _metronomeBpm.toDouble(),
                      min: 150,
                      max: 300,
                      divisions: 30,
                      label: '$_metronomeBpm',
                      onChanged: (v) =>
                          update(() => _metronomeBpm = v.round()),
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    child: Text('$_metronomeBpm',
                        textAlign: TextAlign.right,
                        style: AppTheme.timerStyle(fontSize: 24)),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }

  /// 設定の増減コントロール（大きな数字 + −/＋ボタン。押し続けると速く進む）
  Widget _stepper(
    String label,
    String value,
    String unit, {
    required VoidCallback? onMinus,
    required VoidCallback? onPlus,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label,
                maxLines: 1,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.muted)),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(value, style: AppTheme.timerStyle(fontSize: 40)),
                const SizedBox(width: 2),
                Text(unit,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              RepeatIconButton(icon: Icons.remove, onTap: onMinus),
              const SizedBox(width: 8),
              RepeatIconButton(icon: Icons.add, onTap: onPlus),
            ],
          ),
        ],
      ),
    );
  }

  // ----------------------------------------
  //  練習中の画面（READY / GO / REST / FINISH）
  // ----------------------------------------

  Widget _buildRunning() {
    final fg = _foregroundColor;

    // 上の区切りバー用: 走り終えた本数と、いま走っている1本の進み具合
    int completedRounds = 0;
    double currentFill = 0;
    if (_phase == PracticePhase.sprint) {
      completedRounds = _currentRound - 1;
      currentFill = 1 - _remainingMs / (_sprintSec * 1000);
    } else if (_phase == PracticePhase.rest) {
      completedRounds = _currentRound;
    } else if (_phase == PracticePhase.finished) {
      completedRounds = _totalRounds;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        children: [
          // --- 上段: ラウンド + 状態 ---
          Row(
            children: [
              Text(
                'ROUND $_currentRound / $_totalRounds',
                style: AppTheme.labelStyle(fontSize: 20, color: fg),
              ),
              const Spacer(),
              if (_isPaused)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: fg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(l.paused,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: _backgroundColor)),
                )
              else if (_isRecordingEnabled)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _recorder.isRecording
                          ? Icons.fiber_manual_record
                          : Icons.videocam,
                      size: 16,
                      color: _recorder.isRecording ? AppTheme.recordRed : fg,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _recorder.isRecording
                          ? l.recordingSavedCount(_recorder.savedCount)
                          : l.savedCount(_recorder.savedCount),
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: fg),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          _RoundSegments(
            total: _totalRounds,
            completed: completedRounds,
            currentFill: currentFill.clamp(0.0, 1.0).toDouble(),
            color: fg,
          ),

          // --- 中央: 状態の見出し + 大きな残り秒数 ---
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: _buildCenter(fg),
              ),
            ),
          ),

          // --- 下段: この区間の残り時間バー + ボタン ---
          _buildPhaseBar(fg),
          const SizedBox(height: 16),
          _buildButtons(fg),
        ],
      ),
    );
  }

  /// 画面中央（見出し + 数字）
  Widget _buildCenter(Color fg) {
    String word = '';
    String caption = '';
    if (_phase == PracticePhase.countdown) {
      word = 'READY';
      caption = l.captionReady;
    } else if (_phase == PracticePhase.sprint) {
      word = 'GO';
      caption = _currentRound >= _totalRounds ? l.captionLastOne : l.ride;
    } else if (_phase == PracticePhase.rest) {
      word = 'REST';
      caption = l.captionNext(_currentRound + 1);
    } else if (_phase == PracticePhase.finished) {
      word = 'FINISH';
      caption = l.captionFinished(_totalRounds);
    }

    final showDigits =
        _phase == PracticePhase.sprint || _phase == PracticePhase.rest;
    // カウントアップのときは、この区間（走る／休む）が始まってからの経過時間
    final phaseMs =
        (_phase == PracticePhase.sprint ? _sprintSec : _restSec) * 1000;
    final digitText = _isCountUp
        ? _formatElapsed(math.max(phaseMs - _remainingMs, 0))
        // カウントダウンは声と同じ「あと何秒」で出す（小数にすると声と1秒ずれて見える）
        : '${wholeSecondsLeft(_remainingMs)}';
    // 数字の桁数が変わっても全体の大きさが変わらないよう、最低「00.0」の幅を確保する
    const digitSize = 220.0;
    final digitCount = math.max(digitText.replaceAll('.', '').length, 3);
    final digitBoxWidth = digitSize * (0.52 * digitCount + 0.26);
    // 休憩のラスト3秒は数字を黄緑にして「もうすぐ走る」を知らせる
    final digitColor =
        _phase == PracticePhase.rest && _isLastSeconds ? AppTheme.volt : fg;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 見出しは状態が変わるたびに下からスッと入れ替わる
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.35),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: Text(
            word,
            key: ValueKey<PracticePhase>(_phase),
            style: AppTheme.displayStyle(
              fontSize: showDigits ? 64 : 120,
              color: fg,
              letterSpacing: 2,
            ),
          ),
        ),
        if (showDigits)
          Opacity(
            opacity: _isPaused ? 0.35 : 1,
            child: ScaleTransition(
              scale: _beatScale,
              child: SizedBox(
                width: digitBoxWidth,
                child: Center(
                  child: TimerText(
                    digitText,
                    style: AppTheme.timerStyle(
                        fontSize: digitSize, color: digitColor),
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Text(
          caption,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: fg.withValues(alpha: 0.75),
          ),
        ),
      ],
    );
  }

  /// この区間の残り時間バー（READY中はGO!に向かって伸び、走る・休むは減っていく）
  Widget _buildPhaseBar(Color fg) {
    if (_phase == PracticePhase.countdown) {
      return AnimatedBuilder(
        animation: _readyController,
        builder: (context, _) => _bar(fg, _readyController.value),
      );
    }
    if (_phase == PracticePhase.sprint || _phase == PracticePhase.rest) {
      final totalMs =
          (_phase == PracticePhase.sprint ? _sprintSec : _restSec) * 1000;
      return _bar(fg, (_remainingMs / totalMs).clamp(0.0, 1.0).toDouble());
    }
    return const SizedBox(height: 8);
  }

  Widget _bar(Color fg, double fraction) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Container(
        height: 8,
        color: fg.withValues(alpha: 0.18),
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: fraction,
          heightFactor: 1,
          child: ColoredBox(color: fg),
        ),
      ),
    );
  }

  /// 下のボタン（背景色に合わせて、文字色のベタ塗り or 枠線だけで描く）
  Widget _buildButtons(Color fg) {
    if (_phase == PracticePhase.countdown) {
      // カウントダウン中は中止のみ（スタート音再生中のため一時停止は不可）
      return _bigButton(
        label: 'STOP',
        background: Colors.transparent,
        foreground: fg,
        borderColor: fg,
        onTap: _onCancel,
      );
    }
    if (_phase == PracticePhase.sprint || _phase == PracticePhase.rest) {
      // 一時停止（または再開）と STOP を横並びで表示
      return Row(
        children: [
          Expanded(
            flex: 3,
            child: _bigButton(
              label: _isPaused ? l.resume : l.pause,
              icon: _isPaused ? Icons.play_arrow : Icons.pause,
              latin: false,
              background: fg,
              foreground: _backgroundColor,
              onTap: _isPaused ? _onResume : _onPause,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: _bigButton(
              label: 'STOP',
              background: Colors.transparent,
              foreground: fg,
              borderColor: fg,
              onTap: _onCancel,
            ),
          ),
        ],
      );
    }
    // 終了画面
    return _bigButton(
      label: 'RESET',
      background: AppTheme.ink,
      foreground: AppTheme.volt,
      onTap: _onReset,
    );
  }

  /// 画面下の大きなボタン
  Widget _bigButton({
    required String label,
    required Color background,
    required Color foreground,
    required VoidCallback onTap,
    Color? borderColor,
    IconData? icon,
    bool latin = true,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 64,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: borderColor != null
              ? BorderSide(color: borderColor, width: 2)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 26, color: foreground),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: latin
                      ? AppTheme.displayStyle(
                          fontSize: 30,
                          color: foreground,
                          letterSpacing: 3,
                        )
                      : TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: foreground,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// ラウンドの区切りバー（1マス = 1本。走り終えたマスが塗られていく）
class _RoundSegments extends StatelessWidget {
  final int total;

  /// 走り終えた本数
  final int completed;

  /// いま走っている1本の進み具合（0.0〜1.0）
  final double currentFill;
  final Color color;

  const _RoundSegments({
    required this.total,
    required this.completed,
    required this.currentFill,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < total; i++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i == total - 1 ? 0 : 4),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: Container(
                  height: 6,
                  color: color.withValues(alpha: 0.2),
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: i < completed
                        ? 1.0
                        : (i == completed ? currentFill : 0.0),
                    heightFactor: 1,
                    child: ColoredBox(color: color),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
