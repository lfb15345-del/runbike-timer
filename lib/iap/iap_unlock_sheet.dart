import 'package:flutter/material.dart';
import '../theme.dart';
import 'iap_manager.dart';
import 'iap_strings.dart';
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

  /// 購入ボタンの文字。紹介コードが合っているときは、元の価格を消し線にして値引き後の価格を並べる
  Widget _buyLabel(String buyBtn, String? price, String? partnerPrice) {
    const style = TextStyle(fontSize: 16, fontWeight: FontWeight.w900);
    if (partnerPrice == null) {
      return Text(price != null ? '$buyBtn（$price）' : buyBtn, style: style);
    }
    return Text.rich(
      TextSpan(children: [
        TextSpan(text: '$buyBtn（'),
        if (price != null && price != partnerPrice) ...[
          TextSpan(
            text: price,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.lineThrough,
              decorationColor: AppTheme.volt,
            ),
          ),
          const TextSpan(text: ' '),
        ],
        TextSpan(text: '$partnerPrice）'),
      ]),
      style: style,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = IapStrings.of(context, IapManager.remainingRuns);
    final price = IapManager.localizedPrice;
    final partnerPrice = IapManager.partnerPrice(_refController.text);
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
                      : FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _buyLabel(s.buyBtn, price, partnerPrice),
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

              // 任意の「紹介コード」欄（合っていれば値引き価格に変わる。Android紹介リンク経由なら自動入力）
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
                    suffixIcon: partnerPrice != null
                        ? Icon(Icons.check_circle, color: AppTheme.deepGreen)
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppTheme.line),
                    ),
                  ),
                  onChanged: (v) {
                    ReferralTracker.setManualCode(v);
                    setState(() {});
                  },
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
