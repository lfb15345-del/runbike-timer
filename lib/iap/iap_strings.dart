import 'package:flutter/widgets.dart';
import 'iap_manager.dart';

/// 買い切りフル版の案内に出す文（アプリの表示言語7つぶん）
class IapStrings {
  /// 計測画面の小さな帯: 残り回数
  final String badgeLeft;
  /// 計測画面の小さな帯: 体験が終わったとき
  final String badgeEnded;
  /// 計測画面の小さな帯: ボタン
  final String badgeBtn;
  final String title;
  final String endedMsg;
  final String activeMsg;
  final String buyBtn;
  final String oneTimeNote;
  final String haveRefCode;
  final String refLabel;
  final String restoreBtn;
  final String errorMsg;

  const IapStrings({
    required this.badgeLeft,
    required this.badgeEnded,
    required this.badgeBtn,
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

  static IapStrings of(BuildContext context, int remaining) {
    final locale = Localizations.localeOf(context);
    const max = IapManager.maxFreeRuns;
    if (locale.languageCode == 'ja') {
      return IapStrings(
        badgeLeft: '無料体験：あと $remaining/$max 回',
        badgeEnded: '無料体験が終了しました',
        badgeBtn: 'フル版解放',
        title: 'フル版を解放（買い切り）',
        endedMsg: '$max回の無料体験が終わりました。\n一度の購入で、すべての機能をずっと無制限で使えます。',
        activeMsg: '無料体験はあと $remaining 回です。\nフル版にすると回数無制限でずっと使えます。',
        buyBtn: 'フル版を購入する',
        oneTimeNote: '※ 買い切り（月額課金なし・広告なし）',
        haveRefCode: '紹介コードをお持ちの方（任意）',
        refLabel: '紹介コード（任意）',
        restoreBtn: '購入を復元する（機種変更・購入済みの方）',
        errorMsg: '購入を開始できませんでした。通信環境をご確認のうえお試しください。',
      );
    }
    if (locale.languageCode == 'zh' && locale.scriptCode == 'Hant') {
      return IapStrings(
        badgeLeft: '免費體驗：剩餘 $remaining/$max 次',
        badgeEnded: '免費體驗已結束',
        badgeBtn: '解鎖完整版',
        title: '解鎖完整版（一次買斷）',
        endedMsg: '$max次免費體驗已用完。\n一次買斷，永久無限次使用全部功能。',
        activeMsg: '免費體驗還剩 $remaining 次。\n解鎖完整版，即可永久無限次使用。',
        buyBtn: '購買完整版',
        oneTimeNote: '※ 一次買斷，無月費、無廣告',
        haveRefCode: '有推薦碼嗎？（選填）',
        refLabel: '推薦碼（選填）',
        restoreBtn: '回復購買（換手機或已購買）',
        errorMsg: '目前無法進行購買，請檢查網路後再試一次。',
      );
    }
    if (locale.languageCode == 'zh') {
      return IapStrings(
        badgeLeft: '免费体验：剩余 $remaining/$max 次',
        badgeEnded: '免费体验已结束',
        badgeBtn: '解锁完整版',
        title: '解锁完整版（一次买断）',
        endedMsg: '$max次免费体验已用完。\n一次买断即可永久无限次使用全部功能，无月费无广告。',
        activeMsg: '当前免费体验剩余 $remaining 次。\n解锁完整版即可永久无限次使用。',
        buyBtn: '立即解锁完整版',
        oneTimeNote: '※ 一次买断，无月费、无广告',
        haveRefCode: '有推荐码？（选填）',
        refLabel: '推荐码（选填）',
        restoreBtn: '恢复已购买项目（换手机或已购用户）',
        errorMsg: '暂时无法发起购买，请检查网络后重试。',
      );
    }
    if (locale.languageCode == 'ko') {
      return IapStrings(
        badgeLeft: '무료 체험: $remaining/$max회 남음',
        badgeEnded: '무료 체험이 끝났습니다',
        badgeBtn: '전체 버전',
        title: '전체 버전 구매 (1회 결제)',
        endedMsg: '무료 체험 $max회를 모두 사용했습니다.\n한 번만 결제하면 모든 기능을 계속 무제한으로 사용할 수 있습니다.',
        activeMsg: '무료 체험이 $remaining회 남았습니다.\n전체 버전은 횟수 제한 없이 계속 사용할 수 있습니다.',
        buyBtn: '전체 버전 구매',
        oneTimeNote: '※ 1회 결제 (월 이용료 없음 · 광고 없음)',
        haveRefCode: '추천 코드가 있으신가요? (선택)',
        refLabel: '추천 코드 (선택)',
        restoreBtn: '구매 복원 (기기 변경 · 이미 구매한 경우)',
        errorMsg: '구매를 시작할 수 없습니다. 네트워크 연결을 확인한 후 다시 시도해 주세요.',
      );
    }
    if (locale.languageCode == 'th') {
      return IapStrings(
        badgeLeft: 'ทดลองฟรี: เหลือ $remaining/$max ครั้ง',
        badgeEnded: 'ทดลองฟรีครบแล้ว',
        badgeBtn: 'ปลดล็อก',
        title: 'ปลดล็อกเวอร์ชันเต็ม (จ่ายครั้งเดียว)',
        endedMsg: 'ใช้สิทธิ์ทดลองฟรีครบ $max ครั้งแล้ว\nจ่ายครั้งเดียว ใช้ได้ทุกฟังก์ชันไม่จำกัดตลอดไป',
        activeMsg: 'ทดลองฟรีได้อีก $remaining ครั้ง\nปลดล็อกเวอร์ชันเต็มเพื่อใช้ได้ไม่จำกัดตลอดไป',
        buyBtn: 'ซื้อเวอร์ชันเต็ม',
        oneTimeNote: '* จ่ายครั้งเดียว ไม่มีค่ารายเดือน ไม่มีโฆษณา',
        haveRefCode: 'มีโค้ดแนะนำไหม (ไม่บังคับ)',
        refLabel: 'โค้ดแนะนำ (ไม่บังคับ)',
        restoreBtn: 'กู้คืนการซื้อ',
        errorMsg: 'เริ่มการซื้อไม่ได้ กรุณาตรวจสอบอินเทอร์เน็ตแล้วลองใหม่อีกครั้ง',
      );
    }
    if (locale.languageCode == 'de') {
      return IapStrings(
        badgeLeft: 'Kostenlos testen: noch $remaining/$max',
        badgeEnded: 'Testphase beendet',
        badgeBtn: 'Freischalten',
        title: 'Vollversion freischalten',
        endedMsg: 'Alle $max kostenlosen Starts sind aufgebraucht.\nEinmal kaufen und dauerhaft unbegrenzt nutzen.',
        activeMsg: 'Kostenlose Starts übrig: $remaining.\nMit der Vollversion dauerhaft unbegrenzt nutzen.',
        buyBtn: 'Vollversion kaufen',
        oneTimeNote: '* Einmalkauf – kein Abo, keine Werbung',
        haveRefCode: 'Empfehlungscode vorhanden? (optional)',
        refLabel: 'Empfehlungscode (optional)',
        restoreBtn: 'Kauf wiederherstellen',
        errorMsg: 'Der Kauf konnte nicht gestartet werden. Bitte Verbindung prüfen und erneut versuchen.',
      );
    }
    return IapStrings(
      badgeLeft: 'Free trial: $remaining/$max left',
      badgeEnded: 'Free trial ended',
      badgeBtn: 'Unlock',
      title: 'Unlock Full Version',
      endedMsg: 'You have used all $max free trial runs.\nUnlock permanently with a single one-time purchase.',
      activeMsg: '$remaining free trial runs left.\nUnlock permanently for unlimited use.',
      buyBtn: 'Unlock Full Version',
      oneTimeNote: '* One-time purchase — no subscription, no ads',
      haveRefCode: 'Have a referral code? (Optional)',
      refLabel: 'Referral code (optional)',
      restoreBtn: 'Restore Purchase',
      errorMsg: 'Could not start purchase. Please check your connection and try again.',
    );
  }
}
