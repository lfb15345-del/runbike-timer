import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/store_config.dart';
import '../iap/iap_manager.dart';
import '../iap/iap_strings.dart';
import '../iap/iap_unlock_sheet.dart';
import '../theme.dart';
import 'trial_manager.dart';

/// 言語ごとの表示文（中国直接配布APK専用のためここに完結させる）
class _UnlockStrings {
  final String trialRemaining;
  final String trialEndedBadge;
  final String enterCodeBtn;
  final String dialogTitle;
  final String trialEndedMsg;
  final String trialActiveMsg;
  final String buyButton;
  final String inputLabel;
  final String invalidCode;
  final String cancel;
  final String unlockBtn;
  final String unlockedToast;

  const _UnlockStrings({
    required this.trialRemaining,
    required this.trialEndedBadge,
    required this.enterCodeBtn,
    required this.dialogTitle,
    required this.trialEndedMsg,
    required this.trialActiveMsg,
    required this.buyButton,
    required this.inputLabel,
    required this.invalidCode,
    required this.cancel,
    required this.unlockBtn,
    required this.unlockedToast,
  });

  static _UnlockStrings of(BuildContext context, int remaining) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'zh') {
      return _UnlockStrings(
        trialRemaining: '免费体验：剩余 $remaining/${TrialManager.maxFreeRuns} 次',
        trialEndedBadge: '免费体验已结束',
        enterCodeBtn: '输入解锁码',
        dialogTitle: '解锁完整版',
        trialEndedMsg:
            '${TrialManager.maxFreeRuns}次免费体验已用完。\n购买并输入解锁码即可永久无限次使用（离线也可用）。',
        trialActiveMsg:
            '当前免费体验剩余 $remaining 次。\n输入解锁码后即可永久无限次使用（离线也可用）。',
        buyButton: '购买解锁码（支持微信支付 / 支付宝）',
        inputLabel: '解锁码（例：RB-XXXX-XXXX-XXXX）',
        invalidCode: '解锁码不正确，请检查是否输入有误',
        cancel: '取消',
        unlockBtn: '立即解锁',
        unlockedToast: '已永久解锁完整版，感谢支持！',
      );
    }
    if (code == 'ja') {
      return _UnlockStrings(
        trialRemaining: '無料体験：あと $remaining/${TrialManager.maxFreeRuns} 回',
        trialEndedBadge: '無料体験が終了しました',
        enterCodeBtn: 'コード入力',
        dialogTitle: 'フル版を解除',
        trialEndedMsg:
            '${TrialManager.maxFreeRuns}回の無料体験が終わりました。\n解除コードを入力すると永久に無制限で使えます（オフライン対応）。',
        trialActiveMsg:
            '無料体験はあと $remaining 回です。\n解除コードを入力すると永久に無制限で使えます。',
        buyButton: '解除コードを購入（WeChat Pay / Alipay）',
        inputLabel: '解除コード（例：RB-XXXX-XXXX-XXXX）',
        invalidCode: '解除コードが正しくありません。入力内容を確認してください',
        cancel: 'キャンセル',
        unlockBtn: '解除する',
        unlockedToast: 'フル版を永久解除しました！ありがとうございます！',
      );
    }
    return _UnlockStrings(
      trialRemaining: 'Free trial: $remaining/${TrialManager.maxFreeRuns} left',
      trialEndedBadge: 'Free trial ended',
      enterCodeBtn: 'Enter code',
      dialogTitle: 'Unlock Full Version',
      trialEndedMsg:
          'You have used all ${TrialManager.maxFreeRuns} free trial runs.\nEnter an unlock code for permanent unlimited offline use.',
      trialActiveMsg:
          '$remaining free trial runs left.\nEnter an unlock code for permanent unlimited use.',
      buyButton: 'Buy Unlock Code (WeChat Pay / Alipay)',
      inputLabel: 'Unlock code (e.g. RB-XXXX-XXXX-XXXX)',
      invalidCode: 'Invalid unlock code. Please check and try again.',
      cancel: 'Cancel',
      unlockBtn: 'Unlock',
      unlockedToast: 'Full version unlocked permanently! Thank you!',
    );
  }
}

/// スタート前に体験回数をチェックするヘルパー
/// ・通常ビルドまたは解除済み → そのまま true
/// ・体験回数が残っている → 1回消費して true
/// ・体験回数が0 → 解除ダイアログを出し、解除できたら true
Future<bool> ensureCanStartRun(BuildContext context) async {
  // 1. 中国直接配布APK（10回無料体験＋解除コード）
  if (TrialManager.isActive && !TrialManager.isUnlocked) {
    if (TrialManager.canStartRun) {
      await TrialManager.recordRunUsed();
      return true;
    }
    return UnlockDialog.show(context, trialEnded: true);
  }
  // 2. App Store / Google Play フリーミアム版（10回無料体験＋買い切りアプリ内課金）
  if (IapManager.isActive && !IapManager.isUnlocked) {
    if (IapManager.canStartRun) {
      await IapManager.recordRunUsed();
      return true;
    }
    return IapUnlockSheet.show(context, trialEnded: true);
  }
  return true;
}

/// 待機画面に表示する控えめな体験回数バナー（通常ビルド・解除済みでは何も表示しない）
class TrialStatusBanner extends StatelessWidget {
  const TrialStatusBanner({super.key});

  @override
  Widget build(BuildContext context) {
    if (TrialManager.isActive) {
      return ValueListenableBuilder<int>(
        valueListenable: TrialManager.version,
        builder: (context, _, _) {
          if (TrialManager.isUnlocked) return const SizedBox.shrink();
          return _buildBanner(
            context: context,
            remaining: TrialManager.remainingRuns,
            isIap: false,
            onTap: (ended) => UnlockDialog.show(context, trialEnded: ended),
          );
        },
      );
    }
    if (IapManager.isActive) {
      return ValueListenableBuilder<int>(
        valueListenable: IapManager.version,
        builder: (context, _, _) {
          if (IapManager.isUnlocked) return const SizedBox.shrink();
          return _buildBanner(
            context: context,
            remaining: IapManager.remainingRuns,
            isIap: true,
            onTap: (ended) => IapUnlockSheet.show(context, trialEnded: ended),
          );
        },
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildBanner({
    required BuildContext context,
    required int remaining,
    required bool isIap,
    required Future<bool> Function(bool ended) onTap,
  }) {
    final ended = remaining <= 0;
    final String leftText, endedText, buttonText;
    if (isIap) {
      final s = IapStrings.of(context, remaining);
      (leftText, endedText, buttonText) = (s.badgeLeft, s.badgeEnded, s.badgeBtn);
    } else {
      final s = _UnlockStrings.of(context, remaining);
      (leftText, endedText, buttonText) =
          (s.trialRemaining, s.trialEndedBadge, s.enterCodeBtn);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: ended
              ? AppTheme.signal.withValues(alpha: 0.12)
              : AppTheme.ink.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: ended
                ? AppTheme.signal.withValues(alpha: 0.4)
                : AppTheme.line,
          ),
        ),
        child: Row(
          children: [
            Icon(
              ended ? Icons.lock_outline : Icons.stars_outlined,
              size: 16,
              color: ended ? AppTheme.signal : AppTheme.ink,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                ended ? endedText : leftText,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: ended ? AppTheme.signal : AppTheme.ink,
                ),
              ),
            ),
            TextButton(
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                backgroundColor: AppTheme.ink,
                foregroundColor: AppTheme.volt,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () => onTap(ended),
              child: Text(
                buttonText,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 解除コードの購入リンク＆入力ダイアログ
class UnlockDialog {
  static Future<bool> show(
    BuildContext context, {
    bool trialEnded = false,
  }) async {
    final controller = TextEditingController();
    String? errorText;
    final messenger = ScaffoldMessenger.of(context);
    final s = _UnlockStrings.of(context, TrialManager.remainingRuns);

    final unlocked = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            title: Text(
              s.dialogTitle,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    trialEnded ? s.trialEndedMsg : s.trialActiveMsg,
                    style: const TextStyle(fontSize: 14, height: 1.45),
                  ),
                  if (kCheckoutUrl.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.deepGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                      ),
                      onPressed: () async {
                        final uri = Uri.tryParse(kCheckoutUrl);
                        if (uri != null) {
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        }
                      },
                      icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                      label: Text(
                        s.buyButton,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  TextField(
                    controller: controller,
                    textCapitalization: TextCapitalization.characters,
                    autocorrect: false,
                    decoration: InputDecoration(
                      labelText: s.inputLabel,
                      hintText: 'RB-XXXX-XXXX-XXXX',
                      errorText: errorText,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(s.cancel),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.ink,
                  foregroundColor: AppTheme.volt,
                ),
                onPressed: () async {
                  final ok = await TrialManager.tryUnlock(controller.text);
                  if (!dialogContext.mounted) return;
                  if (ok) {
                    Navigator.pop(dialogContext, true);
                  } else {
                    setDialogState(() => errorText = s.invalidCode);
                  }
                },
                child: Text(
                  s.unlockBtn,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
      ),
    );

    controller.dispose();
    if (unlocked == true) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(s.unlockedToast),
          duration: const Duration(seconds: 4),
        ),
      );
      return true;
    }
    return false;
  }
}
