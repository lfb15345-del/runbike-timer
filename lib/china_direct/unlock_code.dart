import 'dart:convert';
import 'package:crypto/crypto.dart';

/// 中国直接配布APK向けのオフライン解除コード（RB-XXXX-XXXX-XXXX）
///
/// ・ネット接続なし・サーバーなしで端末内だけで本物かどうかを判定できる
/// ・見間違いやすい 0/O/1/I を除いた32文字（5bit/文字）で構成
/// ・先頭4文字 = 個別ID（20bit）、残り8文字 = HMAC-SHA256 署名（40bit）
/// ・Cloudflare Workers（TypeScript）および手元発行スクリプト（Python）と完全同一仕様
class UnlockCode {
  static const String alphabet = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';

  /// 入力文字列を正規化し、12文字（ID 4文字 + 署名 8文字）を取り出す
  /// 例: "rb-7k3m-9p2x-4w8q" / "RB7K3M9P2X4W8Q" / "7K3M-9P2X-4W8Q" → "7K3M9P2X4W8Q"
  static String? normalizeBody(String raw) {
    final cleaned = raw.toUpperCase().replaceAll(RegExp(r'[\s\-_]+'), '');
    final String body;
    if (cleaned.length == 14 && cleaned.startsWith('RB')) {
      body = cleaned.substring(2);
    } else if (cleaned.length == 12) {
      body = cleaned;
    } else {
      return null;
    }
    for (var i = 0; i < body.length; i++) {
      if (!alphabet.contains(body[i])) return null;
    }
    return body;
  }

  /// 12文字の本体を「RB-XXXX-XXXX-XXXX」形式に整形する
  static String format(String body) =>
      'RB-${body.substring(0, 4)}-${body.substring(4, 8)}-${body.substring(8, 12)}';

  /// ID 4文字から期待される8文字の署名（40bit）を計算する
  static String computeMac(String secret, String id4) {
    final hmac = Hmac(sha256, utf8.encode(secret));
    final bytes = hmac.convert(utf8.encode('RB1:$id4')).bytes;
    // 先頭5バイト（40bit）をビッグエンディアン整数にして5bitずつ8文字へ変換
    var acc = 0;
    for (var i = 0; i < 5; i++) {
      acc = (acc << 8) | bytes[i];
    }
    final buf = StringBuffer();
    for (var i = 7; i >= 0; i--) {
      buf.write(alphabet[(acc >> (i * 5)) & 0x1f]);
    }
    return buf.toString();
  }

  /// 任意の種文字列（StripeのセッションIDなど）から決定論的にコードを生成する
  static String generateFromSeed(String secret, String seed) {
    final hmac = Hmac(sha256, utf8.encode(secret));
    final bytes = hmac.convert(utf8.encode('ID:$seed')).bytes;
    // 先頭3バイトの上位20bitを5bitずつ4文字のIDへ変換
    final top20 = ((bytes[0] << 16) | (bytes[1] << 8) | bytes[2]) >> 4;
    final idBuf = StringBuffer();
    for (var i = 3; i >= 0; i--) {
      idBuf.write(alphabet[(top20 >> (i * 5)) & 0x1f]);
    }
    final id4 = idBuf.toString();
    final mac8 = computeMac(secret, id4);
    return format('$id4$mac8');
  }

  /// 入力されたコードが secret に対して正当かどうかを検証する
  static bool verify(String rawCode, String secret) {
    if (secret.isEmpty) return false;
    final body = normalizeBody(rawCode);
    if (body == null) return false;
    final id4 = body.substring(0, 4);
    final mac8 = body.substring(4, 12);
    final expected = computeMac(secret, id4);
    // 定数時間比較（文字ごとの差分を累積）
    var diff = 0;
    for (var i = 0; i < 8; i++) {
      diff |= mac8.codeUnitAt(i) ^ expected.codeUnitAt(i);
    }
    return diff == 0;
  }
}
