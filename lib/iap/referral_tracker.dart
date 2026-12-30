import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'iap_config.dart';

/// 紹介コード（例: bigshifu）の取得・保存・購入時カウント送信
///
/// ・Android: Google Play の Install Referrer から `?referrer=utm_source=bigshifu` 等を自動取得
/// ・iOS / 手入力: 解除シートの任意欄に入力されたコードを保存
/// ・購入完了時: Cloudflare Worker（/api/referral-conversion）へ1件送信。
///   オフラインで送れなかった分は端末に保留し、次回起動時に自動再送する。
class ReferralTracker {
  static const _channel = MethodChannel('runbike/referral');
  static const _keySavedRef = 'iap_referral_code_v1';
  static const _keyReferrerChecked = 'iap_install_referrer_checked_v1';
  static const _keyPendingPayload = 'iap_pending_referral_conv_v1';
  static const _keySentTxIds = 'iap_sent_referral_txids_v1';

  static String? _savedRef;

  /// 現在保持している紹介コード（小文字・英数字。未設定なら null）
  static String? get currentRef => _savedRef;

  /// テスト用 HTTP クライアント差し替え
  @visibleForTesting
  static Future<http.Response> Function(Uri, Map<String, String>, String)?
      httpPostOverride;

  /// 入力された紹介コードを正規化する（大文字・全角・空白・記号を除去）
  static String? normalizeCode(String? raw) {
    if (raw == null) return null;
    final ascii = raw.replaceAllMapped(
      RegExp(r'[\uFF01-\uFF5E]'),
      (m) => String.fromCharCode(m.group(0)!.codeUnitAt(0) - 0xFEE0),
    );
    final cleaned = ascii.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    if (cleaned.length < 2 || cleaned.length > 32) return null;
    return cleaned;
  }

  /// Google Play Install Referrer の文字列（例: "utm_source=bigshifu&utm_medium=cpc"）から紹介コードを抽出
  static String? parseReferrerString(String? rawReferrer) {
    if (rawReferrer == null || rawReferrer.trim().isEmpty) return null;
    final trimmed = rawReferrer.trim();
    // すでにクエリ形式なら ref / utm_source / utm_campaign の順に探す
    try {
      final decoded = Uri.decodeComponent(trimmed);
      final params = Uri.splitQueryString(decoded);
      for (final key in ['ref', 'utm_source', 'utm_campaign', 'utm_content']) {
        final v = params[key];
        if (v == null || v.isEmpty) continue;
        // Google Play のデフォルト値（google-play / organic / (not set)）は無視
        final lower = v.toLowerCase();
        if (lower == 'google-play' ||
            lower == 'organic' ||
            lower.contains('not set') ||
            lower == 'direct') {
          continue;
        }
        final norm = normalizeCode(v);
        if (norm != null) return norm;
      }
    } catch (_) {
      // クエリ形式でない単純文字列（例: "bigshifu"）も許容
      final norm = normalizeCode(trimmed);
      if (norm != null) return norm;
    }
    return null;
  }

  /// 起動時に1回呼ぶ（保存済みコード読み込み・Android Referrer 自動取得・未送信分の再送）
  static Future<void> init({bool isAndroid = false}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _savedRef = prefs.getString(_keySavedRef);

      if (isAndroid && !(prefs.getBool(_keyReferrerChecked) ?? false)) {
        await prefs.setBool(_keyReferrerChecked, true);
        final raw = await _fetchAndroidInstallReferrer();
        final parsed = parseReferrerString(raw);
        if (parsed != null && (_savedRef == null || _savedRef!.isEmpty)) {
          _savedRef = parsed;
          await prefs.setString(_keySavedRef, parsed);
        }
      }

      // オフライン等で保留されていたカウント送信があれば再送する
      await flushPending();
    } catch (e) {
      debugPrint('紹介コード初期化エラー: $e');
    }
  }

  /// 画面から手入力された紹介コードを保存する
  static Future<void> setManualCode(String rawInput) async {
    final norm = normalizeCode(rawInput);
    _savedRef = norm;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (norm == null) {
        await prefs.remove(_keySavedRef);
      } else {
        await prefs.setString(_keySavedRef, norm);
      }
    } catch (e) {
      debugPrint('紹介コード保存エラー: $e');
    }
  }

  /// アプリ内課金（新規購入）が完了したときに1件カウントを送信する
  static Future<bool> reportPurchase({
    required String platform, // 'ios' or 'android'
    required String txId,
    String? overrideRef,
    String product = kFullUnlockProductId,
  }) async {
    final ref = normalizeCode(overrideRef) ?? _savedRef;
    if (ref == null || txId.trim().isEmpty) return false;

    final prefs = await SharedPreferences.getInstance();
    final sent = prefs.getStringList(_keySentTxIds) ?? <String>[];
    if (sent.contains(txId)) return true; // すでに送信済み

    final payload = jsonEncode({
      'ref': ref,
      'platform': platform,
      'txId': txId,
      'product': product,
    });

    final ok = await _postJson(payload);
    if (ok) {
      sent.add(txId);
      await prefs.setStringList(_keySentTxIds, sent);
      await prefs.remove(_keyPendingPayload);
      return true;
    } else {
      // 通信失敗時は次回起動時に再送できるよう保留保存
      await prefs.setString(_keyPendingPayload, payload);
      return false;
    }
  }

  /// 保留中のカウント送信があれば再送する
  static Future<bool> flushPending() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final pending = prefs.getString(_keyPendingPayload);
      if (pending == null || pending.isEmpty) return false;

      final ok = await _postJson(pending);
      if (ok) {
        try {
          final map = jsonDecode(pending) as Map<String, dynamic>;
          final txId = map['txId']?.toString();
          if (txId != null && txId.isNotEmpty) {
            final sent = prefs.getStringList(_keySentTxIds) ?? <String>[];
            if (!sent.contains(txId)) {
              sent.add(txId);
              await prefs.setStringList(_keySentTxIds, sent);
            }
          }
        } catch (_) {}
        await prefs.remove(_keyPendingPayload);
        return true;
      }
    } catch (e) {
      debugPrint('保留中カウント再送エラー: $e');
    }
    return false;
  }

  static Future<bool> _postJson(String jsonBody) async {
    final uri = Uri.parse(kReferralConversionUrl);
    final headers = {'content-type': 'application/json; charset=utf-8'};
    try {
      final resp = httpPostOverride != null
          ? await httpPostOverride!(uri, headers, jsonBody)
          : await http
              .post(uri, headers: headers, body: jsonBody)
              .timeout(const Duration(seconds: 8));
      return resp.statusCode >= 200 && resp.statusCode < 300;
    } catch (e) {
      debugPrint('紹介カウント送信失敗（あとで再送）: $e');
      return false;
    }
  }

  static Future<String?> _fetchAndroidInstallReferrer() async {
    try {
      return await _channel.invokeMethod<String>('getInstallReferrer');
    } catch (_) {
      return null;
    }
  }

  @visibleForTesting
  static void resetForTest() {
    _savedRef = null;
    httpPostOverride = null;
  }
}
