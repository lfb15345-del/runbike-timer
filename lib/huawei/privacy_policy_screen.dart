import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import 'privacy_policy_content.dart';

/// アプリの中で読めるプライバシーポリシー（華為版だけ。ネットなしで読める）
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  /// この画面を開く（同意画面・コース設定タブから呼ぶ）
  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    const body = TextStyle(fontSize: 15, height: 1.7, color: Colors.black87);
    return Scaffold(
      appBar: AppBar(title: Text(l.privacyPolicy)),
      body: SafeArea(
        child: SelectionArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            children: [
              Text(PrivacyPolicyContent.title,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w900, height: 1.4)),
              const SizedBox(height: 6),
              Text(PrivacyPolicyContent.dates,
                  style: const TextStyle(fontSize: 13, color: Colors.grey)),
              const SizedBox(height: 14),
              Text(PrivacyPolicyContent.intro, style: body),
              for (final s in PrivacyPolicyContent.sections) ...[
                const SizedBox(height: 22),
                Text(s.heading,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.ink)),
                const SizedBox(height: 6),
                for (final p in s.paragraphs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(p, style: body),
                  ),
                for (final b in s.bullets)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('•  ', style: body),
                        Expanded(child: Text(b, style: body)),
                      ],
                    ),
                  ),
                for (final p in s.after)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(p, style: body),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
