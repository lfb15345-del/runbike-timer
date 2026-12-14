import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/store_config.dart';
import '../l10n/app_localizations.dart';

/// 新しい版のお知らせ（直接配布のAPK＝中国向けだけ）。
/// App Store・Google Play の版はお店が自動で更新するので、何もしない。
/// 起動したときに購入ページ（runbike.hrv-research.com。中国でも開ける）に置いた版の番号を読み、
/// いまの版より新しければ「新しい版があります」を出す。
class UpdateChecker {
  UpdateChecker._();

  /// 最新の版の番号を置いている場所（中身の例: {"version":"1.2.9","build":33,"url":"https://…/"}）
  static const String infoUrl =
      'https://runbike.hrv-research.com/app-version.json';

  static const String _keyLastShown = 'update_notice_last_shown';

  /// お知らせを出すビルドかどうか
  static bool get isEnabled => kChinaDirectBuild && !kIsWeb;

  /// 新しい版があれば知らせる。ネットにつながらないときなどは何も出さない
  static Future<void> checkAndNotify(BuildContext context) async {
    if (!isEnabled) return;
    try {
      final latest = await _fetchLatest();
      if (latest == null) return;
      final current =
          int.tryParse((await PackageInfo.fromPlatform()).buildNumber) ?? 0;
      if (!isNewer(latest.build, current)) return;
      // 「あとで」を押した人に毎回出すとうるさいので、1日1回まで
      final prefs = await SharedPreferences.getInstance();
      final today = DateTime.now().toIso8601String().substring(0, 10);
      if (prefs.getString(_keyLastShown) == today) return;
      await prefs.setString(_keyLastShown, today);
      if (!context.mounted) return;
      await _showNotice(context, latest);
    } catch (_) {
      // 失敗しても使うのに困らないので、何もしない
    }
  }

  /// 置いてある版のほうが新しいか（番号が読めないときは知らせない）
  static bool isNewer(int latestBuild, int currentBuild) =>
      currentBuild > 0 && latestBuild > currentBuild;

  /// 置いてある JSON を読む。形がおかしければ null
  static LatestVersion? parse(String body) {
    final json = jsonDecode(body);
    if (json is! Map) return null;
    final version = json['version'];
    final build = json['build'];
    final url = json['url'];
    if (version is! String || build is! int || url is! String) return null;
    if (!url.startsWith('https://')) return null;
    return LatestVersion(version: version, build: build, url: url);
  }

  static Future<LatestVersion?> _fetchLatest() async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
    try {
      final request = await client.getUrl(Uri.parse(infoUrl));
      final response =
          await request.close().timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return null;
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 8));
      return parse(body);
    } finally {
      client.close(force: true);
    }
  }

  static Future<void> _showNotice(
      BuildContext context, LatestVersion latest) {
    final l = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.updateAvailable(latest.version)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l.updateLater),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              launchUrl(Uri.parse(latest.url),
                  mode: LaunchMode.externalApplication);
            },
            child: Text(l.updateDownload),
          ),
        ],
      ),
    );
  }
}

/// 置いてある最新の版
class LatestVersion {
  const LatestVersion(
      {required this.version, required this.build, required this.url});

  final String version;
  final int build;
  final String url;
}
