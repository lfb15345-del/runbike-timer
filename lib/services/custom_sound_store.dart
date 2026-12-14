import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/sound_config.dart';
import 'sound_service.dart';

/// 選んだばかりの音のファイル（まだ保存していない）
class PickedSound {
  final String filePath; // アプリの中に写したファイルの場所
  final String name; // 元のファイル名（画面に出す用）
  final int durationMs; // 音の長さ

  const PickedSound(this.filePath, this.name, this.durationMs);
}

/// 「自分の音」（使う人が自分で用意したスタート音）を覚えておく係。
/// - 音のファイルはアプリの中（書類フォルダの custom_sound/）に写して使う。
///   スマホの外に送ることはない
/// - 覚えるのは「ファイル名・元の名前・ポーンの位置・長さ」の4つ（shared_preferences）
/// - iPhone はアップデートのたびにアプリの置き場所の住所が変わるので、
///   ファイルの場所は「ファイル名だけ」覚えて、読み込むときに組み立て直す
class CustomSoundStore {
  CustomSoundStore._();

  static const _folderName = 'custom_sound';
  static const _keyFile = 'custom_sound_file';
  static const _keyName = 'custom_sound_name';
  static const _keyGoMs = 'custom_sound_go_ms';
  static const _keyDurationMs = 'custom_sound_duration_ms';

  /// 保存済みの「自分の音」。まだ設定していなければ null
  static StartSound? current;

  /// 画面に出す元のファイル名
  static String currentName = '';

  /// 保存済みの音の長さ（ミリ秒）
  static int currentDurationMs = 0;

  /// Web版では使えない（スマホの中のファイルを鳴らせないため）
  static bool get isSupported => !kIsWeb;

  /// 選べる音のファイルの種類（音楽ファイルと、音の入った動画）
  static const XTypeGroup _audioTypes = XTypeGroup(
    label: 'audio',
    extensions: <String>['mp3', 'm4a', 'wav', 'aac', 'caf', 'mp4', 'mov'],
    mimeTypes: <String>['audio/*', 'video/mp4', 'video/quicktime'],
    uniformTypeIdentifiers: <String>[
      'public.audio',
      'public.mpeg-4',
      'com.apple.quicktime-movie',
    ],
  );

  static Future<Directory> _folder() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/$_folderName');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// 保存済みの「自分の音」を読み込む（アプリ起動時・計測画面を開いたとき）
  static Future<void> load() async {
    if (!isSupported) return;
    final prefs = await SharedPreferences.getInstance();
    final fileName = prefs.getString(_keyFile);
    final goMs = prefs.getInt(_keyGoMs);
    final durationMs = prefs.getInt(_keyDurationMs);
    if (fileName == null || goMs == null || durationMs == null) {
      current = null;
      return;
    }
    final file = File('${(await _folder()).path}/$fileName');
    if (!await file.exists()) {
      current = null; // ファイルが消えていたら「未設定」に戻す
      return;
    }
    currentName = prefs.getString(_keyName) ?? '';
    currentDurationMs = durationMs;
    current = build(file.path, goMs, durationMs);
  }

  /// 鳴らす直前に使う: 「自分の音」なら、いま保存されている最新のファイルに差し替える
  /// （別のタブで音を選び直すと前のファイルは消えるので、古い場所を鳴らさないように）
  static StartSound resolve(StartSound sound) {
    if (sound.key != SoundConfig.customKey) return sound;
    return current ?? sound;
  }

  /// 前回選んだスタート音を key から戻す（アプリを開き直したとき用）。
  /// 「自分の音」は load() で読み込んだものを使う（無くなっていたら基本音）
  static StartSound restore(String? key) {
    if (key == null) return SoundConfig.basic;
    if (key == SoundConfig.customKey) return current ?? SoundConfig.basic;
    return SoundConfig.byKey(key);
  }

  /// 「自分の音」のスタート音を組み立てる
  static StartSound build(String filePath, int goMs, int durationMs) {
    return StartSound(
      key: SoundConfig.customKey,
      label: 'custom',
      filePath: filePath,
      offsetMs: goMs,
      bgmDelayMs: bgmDelayFor(durationMs, goMs),
    );
  }

  /// 大会でよく使われているスタート音（3種類）の「音の長さ → 合図の位置」。
  /// v1.2.3 までこのアプリに入っていた音と同じなので、合図の位置は分かっている
  /// （音そのものはアプリに入れていない。数字だけ）。
  /// 同じ長さのファイルを選んだら、合図の位置を自動で合わせる
  static const Map<int, int> _knownGoByDuration = {
    14263: 10600, // 基本
    19200: 15500, // 決勝
    23745: 20050, // 準決勝
  };

  /// 長さの誤差をどこまで許すか（スマホや形式によって長さが少しずれるため）
  static const int _knownToleranceMs = 300;

  /// 選んだ音が「よく使われているスタート音」と同じ長さなら、その合図の位置を返す。
  /// 違えば null（自分で「今！」を押して合わせてもらう）
  static int? knownGoMsFor(int durationMs) {
    for (final entry in _knownGoByDuration.entries) {
      if ((durationMs - entry.key).abs() <= _knownToleranceMs) {
        return entry.value;
      }
    }
    return null;
  }

  /// 走行中BGMを始めるまでの待ち時間。
  /// 合図（ポーン）のあとに残っている音が鳴り終わってから始める（最大5秒）
  static int bgmDelayFor(int durationMs, int goMs) {
    final tailMs = durationMs - goMs;
    return (tailMs + 250).clamp(0, 5000).toInt();
  }

  /// 音のファイルを選んでもらい、アプリの中に写す。
  /// やめた・読めないファイルだったときは null
  /// （読めなかったときは [onUnreadable] を呼ぶ）
  static Future<PickedSound?> pickFile({void Function()? onUnreadable}) async {
    if (!isSupported) return null;
    final XFile? picked =
        await openFile(acceptedTypeGroups: const <XTypeGroup>[_audioTypes]);
    if (picked == null) return null; // 選ぶのをやめた

    final name = picked.name;
    final dot = name.lastIndexOf('.');
    final ext = dot >= 0 ? name.substring(dot + 1).toLowerCase() : 'mp3';
    // 毎回ちがう名前で写す（同じ名前だと、前の音が残って鳴ることがあるため）
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final dest = File('${(await _folder()).path}/start_$stamp.$ext');
    try {
      await dest.writeAsBytes(await picked.readAsBytes(), flush: true);
    } catch (_) {
      onUnreadable?.call();
      return null;
    }

    final durationMs = await SoundService.fileDurationMs(dest.path);
    if (durationMs == null || durationMs <= 0) {
      await _deleteQuietly(dest);
      onUnreadable?.call();
      return null;
    }
    return PickedSound(dest.path, name, durationMs);
  }

  /// 「自分の音」を保存する。前のファイルは消す
  static Future<void> save({
    required String filePath,
    required String name,
    required int goMs,
    required int durationMs,
  }) async {
    final fileName = filePath.split(RegExp(r'[/\\]')).last;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyFile, fileName);
    await prefs.setString(_keyName, name);
    await prefs.setInt(_keyGoMs, goMs);
    await prefs.setInt(_keyDurationMs, durationMs);
    currentName = name;
    currentDurationMs = durationMs;
    current = build(filePath, goMs, durationMs);
    await _cleanUp(keep: fileName);
  }

  /// 保存しないで閉じたとき: 写したけど使わなかったファイルを片づける
  static Future<void> discard(String filePath) async {
    if (current?.filePath == filePath) return; // 使っている音は消さない
    await _deleteQuietly(File(filePath));
  }

  /// custom_sound/ の中の、使っていないファイルを消す
  static Future<void> _cleanUp({required String keep}) async {
    final dir = await _folder();
    await for (final entity in dir.list()) {
      if (entity is File && !entity.path.endsWith('/$keep') &&
          !entity.path.endsWith('\\$keep')) {
        await _deleteQuietly(entity);
      }
    }
  }

  static Future<void> _deleteQuietly(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }
}
