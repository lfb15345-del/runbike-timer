import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemNavigator;
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/runbike_mark.dart';
import 'privacy_policy_screen.dart';

/// 華為（中国本土）版だけ: 最初の起動でプライバシーポリシーへの同意をもらう入口
///
/// ・同意するまでアプリ本体（child）は作らない
/// ・「不同意」→「不同意だと使えません（もう一度見る／アプリを終了）」の2段階
/// ・同意したことは端末に覚えておき、2回目からは出さない
///   （ポリシーを大きく変えたら _consentKey の末尾の版を上げると、もう一度聞ける）
class ConsentGate extends StatefulWidget {
  final Widget child;
  const ConsentGate({super.key, required this.child});

  static const String _consentKey = 'privacy_consent_v1';

  @override
  State<ConsentGate> createState() => _ConsentGateState();
}

class _ConsentGateState extends State<ConsentGate> {
  /// null = 読み込み中、false = まだ同意していない、true = 同意済み
  bool? _agreed;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    var agreed = false;
    try {
      agreed =
          await SharedPreferencesAsync().getBool(ConsentGate._consentKey) ??
              false;
    } catch (e) {
      debugPrint('同意の読み込みエラー: $e');
    }
    if (!mounted) return;
    setState(() => _agreed = agreed);
    if (!agreed) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _ask());
    }
  }

  /// 同意してもらえるまで聞く（「アプリを終了」を選んだらアプリを閉じる）
  Future<void> _ask() async {
    while (mounted) {
      final agreed = await showConsentDialog(context);
      if (!mounted) return;
      if (agreed) {
        try {
          await SharedPreferencesAsync()
              .setBool(ConsentGate._consentKey, true);
        } catch (e) {
          debugPrint('同意の保存エラー: $e');
        }
        if (mounted) setState(() => _agreed = true);
        return;
      }
      final viewAgain = await showDeclinedDialog(context);
      if (!mounted) return;
      if (!viewAgain) {
        await SystemNavigator.pop();
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_agreed == true) return widget.child;
    // 同意するまでは、ロゴだけの画面の上に同意の小窓を出す
    return Scaffold(
      backgroundColor: AppTheme.ink,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const RunbikeMark(width: 200),
              const SizedBox(height: 24),
              Text(AppLocalizations.of(context).appTitle,
                  style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 2)),
            ],
          ),
        ),
      ),
    );
  }
}

/// 同意の小窓。「同意」なら true、「不同意」なら false
Future<bool> showConsentDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      final l = AppLocalizations.of(ctx);
      return PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text(l.consentTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.consentBody,
                    style: const TextStyle(fontSize: 15, height: 1.6)),
                const SizedBox(height: 8),
                // ポリシー全文はアプリ内の画面で読める（ネット不要）
                TextButton(
                  style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      foregroundColor: Colors.blue.shade700),
                  onPressed: () => PrivacyPolicyScreen.open(ctx),
                  child: Text(l.consentReadPolicy,
                      style: const TextStyle(
                          fontSize: 15,
                          decoration: TextDecoration.underline)),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              style: TextButton.styleFrom(foregroundColor: Colors.grey.shade700),
              child: Text(l.consentDisagree),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l.consentAgree),
            ),
          ],
        ),
      );
    },
  );
  return result ?? false;
}

/// 「不同意」を押したあとの確認。「もう一度見る」なら true、「アプリを終了」なら false
Future<bool> showDeclinedDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      final l = AppLocalizations.of(ctx);
      return PopScope(
        canPop: false,
        child: AlertDialog(
          content: Text(l.consentDeclinedBody,
              style: const TextStyle(fontSize: 15, height: 1.6)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              style: TextButton.styleFrom(foregroundColor: Colors.grey.shade700),
              child: Text(l.consentExit),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l.consentViewAgain),
            ),
          ],
        ),
      );
    },
  );
  return result ?? true;
}
