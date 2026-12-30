import 'package:flutter/material.dart';
import '../theme.dart';
import 'iap_manager.dart';
import 'referral_tracker.dart';

/// App Store / Google Play の買い切りフル版をワンタップで解放するシート
class IapUnlockSheet extends StatefulWidget {
  final bool trialEnded;

  const IapUnlockSheet({super.key, required this.trialEnded});

  /// シートを表示し、解放できたら true を返す
  static Future<bool> show(BuildContext context, {required bool trialEnded}) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => IapUnlockSheet(trialEnded: trialEnded),
    );
    return IapManager.isUnlocked;
  }

  @override
  State<IapUnlockSheet> createState() => _IapUnlockSheetState();
}

class _IapUnlockSheetState extends State<IapUnlockSheet> {
  late final TextEditingController _refController;
  bool _showRefInput = false;

  @override
  void initState() {
    super.initState();
    final existingRef = ReferralTracker.currentRef ?? '';
    _refController = TextEditingController(text: existingRef);
    _showRefInput = existingRef.isNotEmpty;
    IapManager.version.addListener(_onIapChange);
  }

  @override
  void dispose() {
    IapManager.version.removeListener(_onIapChange);
    _refController.dispose();
    super.dispose();
  }

  void _onIapChange() {
    if (!mounted) return;
    if (IapManager.isUnlocked) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = _IapStrings.of(context, IapManager.remainingRuns);
    final price = IapManager.localizedPrice;
    final busy = IapManager.isBusy;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.line,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                s.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.trialEnded ? s.endedMsg : s.activeMsg,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: AppTheme.muted,
                ),
              ),
              const SizedBox(height: 16),

              // 1タップ買い切り購入ボタン
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: busy
                      ? null
                      : () => IapManager.buyFullUnlock(
                            referralCode: _refController.text,
                          ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.ink,
                    foregroundColor: AppTheme.volt,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: busy
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppTheme.volt,
                          ),
                        )
                      : Text(
                          price != null ? '${s.buyBtn}（$price）' : s.buyBtn,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                s.oneTimeNote,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: AppTheme.muted),
              ),

              if (IapManager.lastError != null) ...[
                const SizedBox(height: 8),
                Text(
                  s.errorMsg,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.goRed,
                  ),
                ),
              ],

              const SizedBox(height: 12),

              // 任意の「紹介コード」欄（Bigshifu等のカウント用。Android紹介リンク経由なら自動入力）
              if (!_showRefInput)
                Center(
                  child: TextButton(
                    onPressed: () => setState(() => _showRefInput = true),
                    child: Text(
                      s.haveRefCode,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.muted,
                      ),
                    ),
                  ),
                )
              else
                TextField(
                  controller: _refController,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: s.refLabel,
                    hintText: 'bigshifu',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppTheme.line),
                    ),
                  ),
                  onChanged: (v) => ReferralTracker.setManualCode(v),
                ),

              const SizedBox(height: 4),

              // 購入を復元（機種変更・既存購入者向け）
              Center(
                child: TextButton(
                  onPressed: busy ? null : IapManager.restorePurchases,
                  child: Text(
                    s.restoreBtn,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.deepGreen,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IapStrings {
  final String title;
  final String endedMsg;
  final String activeMsg;
  final String buyBtn;
  final String oneTimeNote;
  final String haveRefCode;
  final String refLabel;
  final String restoreBtn;
  final String errorMsg;

  const _IapStrings({
    required this.title,
    required this.endedMsg,
    required this.activeMsg,
    required this.buyBtn,
    required this.oneTimeNote,
    required this.haveRefCode,
    required this.refLabel,
    required this.restoreBtn,
    required this.errorMsg,
  });

  static _IapStrings of(BuildContext context, int remaining) {
    final code = Localizations.localeOf(context).languageCode;
    if (code == 'ja') {
      return _IapStrings(
        title: 'フル版を解放（買い切り）',
        endedMsg:
            '${IapManager.maxFreeRuns}回の無料体験が終わりました。\n一度の購入で、すべての機能をずっと無制限で使えます。',
        activeMsg:
            '無料体験はあと $remaining 回です。\nフル版にすると回数無制限でずっと使えます。',
        buyBtn: 'フル版を購入する',
        oneTimeNote: '※ 買い切り（月額課金なし・広告なし）',
        haveRefCode: '紹介コードをお持ちの方（任意）',
        refLabel: '紹介コード（任意）',
        restoreBtn: '購入を復元する（機種変更・購入済みの方）',
        errorMsg: '購入を開始できませんでした。通信環境をご確認のうえお試しください。',
      );
    }
    if (code == 'zh') {
      return _IapStrings(
        title: '解锁完整版（一次买断）',
        endedMsg:
            '${IapManager.maxFreeRuns}次免费体验已用完。\n一次买断即可永久无限次使用全部功能，无月费无广告。',
        activeMsg: '当前免费体验剩余 $remaining 次。\n解锁完整版即可永久无限次使用。',
        buyBtn: '立即解锁完整版',
        oneTimeNote: '※ 一次买断，无月费、无广告',
        haveRefCode: '有推荐码？（选填）',
        refLabel: '推荐码（选填）',
        restoreBtn: '恢复已购买项目（换手机或已购用户）',
        errorMsg: '暂时无法发起购买，请检查网络后重试。',
      );
    }
    return _IapStrings(
      title: 'Unlock Full Version',
      endedMsg:
          'You have used all ${IapManager.maxFreeRuns} free trial runs.\nUnlock permanently with a single one-time purchase.',
      activeMsg:
          '$remaining free trial runs left.\nUnlock permanently for unlimited use.',
      buyBtn: 'Unlock Full Version',
      oneTimeNote: '* One-time purchase — no subscription, no ads',
      haveRefCode: 'Have a referral code? (Optional)',
      refLabel: 'Referral code (optional)',
      restoreBtn: 'Restore Purchase',
      errorMsg: 'Could not start purchase. Please check your connection and try again.',
    );
  }
}
