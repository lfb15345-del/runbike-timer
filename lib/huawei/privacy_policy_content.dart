// 華為（中国本土）版のアプリ内プライバシーポリシーの中身（簡体字中国語）
//
// ★ ストアに出す公開ページ（配布用/中国向け/華為/隐私政策_下書き.html）と同じ文にしておくこと。
//   どちらかを直したら、もう片方も同じに直す。
// ★ 下の PrivacyPolicyInfo の【】の4つは、まだ決まっていない（本人が決める）。
//   ・developerName は華為の本人確認で通った開発者名と同じにする（違うと審査で落ちる）
//   ・appName は華為のストアに出す名前・アプリのホーム画面の名前と同じにする

/// まだ決まっていない項目（ここ1か所だけ直せばアプリ内の表示が全部変わる）
class PrivacyPolicyInfo {
  /// アプリの名前（ホーム画面の名前は「平衡车计时器」= android/app/src/main/res/values-zh）
  static const String appName = '平衡车计时器';

  /// 【要決定】開発者名（華為で本人確認した名前と同じにする）
  static const String developerName = '【开发者名称】';

  /// 【要決定】問い合わせ先のメール
  static const String contactEmail = '【联系邮箱】';

  /// 【要決定】更新日・施行日
  static const String updatedDate = '【2026年12月X日】';
  static const String effectiveDate = '【2026年12月X日】';
}

/// ポリシーの1つの章（見出し＋段落＋箇条書き）
class PolicySection {
  final String heading;
  final List<String> paragraphs;
  final List<String> bullets;

  /// 箇条書きのあとに続く段落
  final List<String> after;

  const PolicySection(this.heading,
      {this.paragraphs = const [], this.bullets = const [], this.after = const []});
}

class PrivacyPolicyContent {
  static String get title => '《${PrivacyPolicyInfo.appName}》隐私政策';

  static String get dates =>
      '更新日期：${PrivacyPolicyInfo.updatedDate}　生效日期：${PrivacyPolicyInfo.effectiveDate}';

  static String get intro =>
      '《${PrivacyPolicyInfo.appName}》（以下简称“本应用”）由个人开发者${PrivacyPolicyInfo.developerName}（日本）开发，'
      '用于儿童平衡车（滑步车）的出发练习、计时和记录。我们非常重视您和孩子的个人信息保护。'
      '本应用完全不联网，不收集、不上传任何个人信息。请您在使用前仔细阅读本政策。';

  static List<PolicySection> get sections => [
        const PolicySection('一、我们收集的信息', paragraphs: [
          '本应用不收集任何个人信息。您输入的孩子名字、计时成绩、赛道信息等数据，只保存在您的手机本机，'
              '不会发送到任何服务器，开发者也无法查看。',
        ]),
        const PolicySection('二、本应用申请的权限及用途', bullets: [
          '相机：用于录下孩子骑行的视频。仅在您使用录像功能时调用。',
          '麦克风：用于录像时同时录制声音。仅在您使用录像功能时调用。',
          '存储／相册：用于把录好的视频保存到手机相册。',
          '前台服务（通知）：用于计时和练习过程中切换到其他应用时，计时不中断。',
        ], after: [
          '以上权限都不是必需的，您可以拒绝，也可以随时在手机“设置”中关闭。拒绝后，录像功能将无法使用，其他功能不受影响。',
        ]),
        const PolicySection('三、第三方SDK', paragraphs: [
          '本应用没有接入任何广告、统计分析、推送、登录等会收集个人信息的第三方SDK。',
          '本应用使用的开源组件（Flutter、camera、audioplayers、sqflite、gal、share_plus、wakelock_plus、'
              'shared_preferences、path_provider 等）只在本机运行，不收集、不上传任何信息。',
        ]),
        const PolicySection('四、信息的共享、转让和公开披露', paragraphs: [
          '本应用不收集个人信息，因此不会向任何第三方共享、转让或公开披露您的个人信息。'
              '只有在您自己使用“分享”功能时，所选的成绩图片或文字才会通过手机系统的分享界面发送到您选择的应用（例如微信）。',
        ]),
        const PolicySection('五、儿童个人信息保护', paragraphs: [
          '本应用面向陪孩子练习的家长使用。孩子的名字和成绩只保存在本机，开发者不会收集、使用或上传。建议由监护人操作本应用。',
        ]),
        const PolicySection('六、信息的存储和删除', paragraphs: [
          '所有数据只存储在您的手机本机。您可以在应用内删除记录，也可以直接卸载本应用；'
              '卸载后，本机内的全部记录会被删除。已保存到相册的视频，请在相册中自行删除。',
        ]),
        const PolicySection('七、本政策的更新', paragraphs: [
          '如本政策有更新，我们会在本页面公布更新后的内容，并修改上方的更新日期。',
        ]),
        PolicySection('八、联系我们', paragraphs: [
          '如对本政策有任何疑问，请通过以下邮箱联系我们：',
          PrivacyPolicyInfo.contactEmail,
        ]),
      ];
}
