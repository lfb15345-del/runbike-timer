// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '平衡车计时器';

  @override
  String get audioPreparing => '正在准备音效…';

  @override
  String get tapToStart => '点一下开始';

  @override
  String get tapRequiredNote => '为了播放声音，请先点一下屏幕';

  @override
  String get cannotSwitchTabWhileRecording => '录像中无法切换页面';

  @override
  String get tabMeasure => '计时';

  @override
  String get tabPractice => '练习';

  @override
  String get tabAnalysis => '记录·分享';

  @override
  String get tabCourse => '赛道';

  @override
  String get tabWhistle => '哨子';

  @override
  String get cancel => '取消';

  @override
  String get delete => '删除';

  @override
  String get save => '保存';

  @override
  String timeSec(String time) {
    return '$time 秒';
  }

  @override
  String timeSecShort(String time) {
    return '$time秒';
  }

  @override
  String get notSelected => '未选择';

  @override
  String videoSavedToPhotos(String album) {
    return '视频已保存到照片（相册“$album”）';
  }

  @override
  String get videoSavedInApp => '无法保存到照片，已先保存在 App 内';

  @override
  String get videoSaveFailed => '视频保存失败';

  @override
  String get cameraStartFailed => '无法启动相机';

  @override
  String photoAccessDenied(String app) {
    return '未允许访问照片，无法保存视频。\n请到“设置 → $app → 照片”选择“完全访问”';
  }

  @override
  String get practiceRunningStopFirst => '练习正在进行中，请先停止练习再开始';

  @override
  String get cancelled => '已中止';

  @override
  String get viewRecording => '查看录像';

  @override
  String get registerChildFirst => '请先添加小骑士';

  @override
  String personalBest(String time) {
    return '$time 秒　刷新个人最佳！';
  }

  @override
  String recordSaved(String time) {
    return '已记录 $time 秒！';
  }

  @override
  String get chooseChild => '选择小骑士';

  @override
  String get rename => '修改名称';

  @override
  String get addNewChild => '添加小骑士';

  @override
  String get change => '更改';

  @override
  String get deleteConfirmTitle => '确认删除';

  @override
  String deleteChildMessage(String name) {
    return '要删除 $name 吗？\n记录也将无法查看。';
  }

  @override
  String get enterChildName => '输入小骑士的名字';

  @override
  String get childNameHint => '例：小明';

  @override
  String get add => '添加';

  @override
  String get modeSolo => '个人';

  @override
  String get modeTeam => '团队';

  @override
  String get startSound => '出发音';

  @override
  String get runBgm => '骑行中音乐';

  @override
  String get recordVideo => '录像';

  @override
  String get recordingNow => '录像中';

  @override
  String get abort => '中止';

  @override
  String get goal => '终点！';

  @override
  String teamPlace(int rank, String time) {
    return '第$rank名 $time秒';
  }

  @override
  String get nextRace => '下一场';

  @override
  String get btOffset => '蓝牙延迟';

  @override
  String get soundSilent => '无声';

  @override
  String get soundBasic => '基本';

  @override
  String get soundFinal => '决赛';

  @override
  String get soundSemi => '半决赛';

  @override
  String get bgmNone => '无';

  @override
  String get bgmSpeed => '速度';

  @override
  String get bgmRock => '摇滚';

  @override
  String get bgm8bit => '8位';

  @override
  String practiceVideosSaved(int count, String album) {
    return '已将 $count 段骑行视频保存到照片（相册“$album”）';
  }

  @override
  String get measureRunningStopFirst => '计时正在进行中，请先结束计时再开始';

  @override
  String get intervalPractice => '间歇训练';

  @override
  String get total => '合计';

  @override
  String get ride => '骑行';

  @override
  String get rest => '休息';

  @override
  String get rounds => '次数';

  @override
  String get unitSec => '秒';

  @override
  String get unitTimes => '次';

  @override
  String get bgmOff => '无声';

  @override
  String get bgmMetronome => '节拍器';

  @override
  String get bgmUpbeat => '轻快';

  @override
  String get recordEachRide => '每次骑行都录像';

  @override
  String get paused => '已暂停';

  @override
  String recordingSavedCount(int count) {
    return '录像中·已存 $count 段';
  }

  @override
  String savedCount(int count) {
    return '已存 $count 段';
  }

  @override
  String get captionReady => '听到出发音后起跑';

  @override
  String get captionLastOne => '最后一趟！';

  @override
  String captionNext(int n) {
    return '下一趟：第 $n 趟';
  }

  @override
  String captionFinished(int total) {
    return '完成 $total 趟，辛苦了！';
  }

  @override
  String get resume => '继续';

  @override
  String get pause => '暂停';

  @override
  String speedRecordFor(String time) {
    return '$time秒 的速度记录';
  }

  @override
  String get maxSpeedKmh => '最高速度 (km/h)';

  @override
  String get avgSpeedKmh => '平均速度 (km/h)';

  @override
  String shareTitle(String name) {
    return '$name 今天的记录';
  }

  @override
  String shareLine(int n, String time) {
    return '第$n趟：$time秒';
  }

  @override
  String topSpeedValue(String v) {
    return '最高 ${v}km/h';
  }

  @override
  String avgSpeedValue(String v) {
    return '平均 ${v}km/h';
  }

  @override
  String get shareBest => '★最佳';

  @override
  String get resultsCopied => '已复制结果！';

  @override
  String get selectChild => '选择小骑士：';

  @override
  String get todayCount => '今日次数';

  @override
  String get todayBest => '今日最佳';

  @override
  String get allTimeBest => '历史最佳';

  @override
  String get speedRecords => '速度记录';

  @override
  String get bestTopSpeed => '历史最高速度';

  @override
  String get bestAvgSpeed => '历史最佳平均速度';

  @override
  String get todayRides => '今日骑行记录';

  @override
  String get tapSwipeHint => '点一下输入速度／滑动删除';

  @override
  String get noRidesToday => '今天还没有记录';

  @override
  String get deleteRideTitle => '删除记录';

  @override
  String deleteRideMessage(String time) {
    return '要删除 $time秒 的记录吗？';
  }

  @override
  String get shareToday => '分享今日记录';

  @override
  String get registerChildInTimer => '请在“计时”页添加小骑士';

  @override
  String get courseSaved => '已保存赛道信息';

  @override
  String get courseTitle => '赛道设置';

  @override
  String get savedChip => '已保存';

  @override
  String get courseIntro => '可填写今天练习赛道的信息（选填）';

  @override
  String get courseName => '赛道名称';

  @override
  String get courseNameHint => '例：公园赛道';

  @override
  String get courseLength => '赛道全长（m）';

  @override
  String get firstStraight => '起跑直道长度（m）';

  @override
  String exampleNumber(int n) {
    return '例：$n';
  }

  @override
  String get curvesLabel => '弯道数：';

  @override
  String get surfaceLabel => '路面：';

  @override
  String get weatherLabel => '天气：';

  @override
  String get surfaceAsphalt => '沥青';

  @override
  String get surfaceGrass => '草地';

  @override
  String get surfaceIndoor => '室内';

  @override
  String get surfaceGravel => '碎石';

  @override
  String get surfaceOther => '其他';

  @override
  String get weatherSunny => '晴天';

  @override
  String get weatherCloudy => '阴天';

  @override
  String get weatherRain => '雨天';

  @override
  String get weatherWindy => '有风';

  @override
  String get memo => '备注';

  @override
  String get memoHint => '可自由填写备注';

  @override
  String get saveCourse => '保存';

  @override
  String get pastCourses => '以往的赛道';

  @override
  String get pastCoursesNote => '可按日期查看已保存的赛道';

  @override
  String get todayChip => '今天';

  @override
  String get noName => '（未命名）';

  @override
  String courseLengthShort(String v) {
    return '全长${v}m';
  }

  @override
  String courseStraightShort(String v) {
    return '直道${v}m';
  }

  @override
  String courseCurvesShort(int n) {
    return '$n个弯道';
  }

  @override
  String memoValue(String note) {
    return '备注：$note';
  }

  @override
  String get bgNotificationText => '计时进行中（点一下返回）';

  @override
  String get shareFooter =>
      '#平衡车计时器 #儿童平衡车 #滑步车\nhttps://apps.apple.com/app/id6788356167';

  @override
  String get shareImage => '分享图片';

  @override
  String get shareText => '文字';

  @override
  String get cardPersonalBest => '个人最佳！';

  @override
  String get cardShareButton => '分享这张图片';

  @override
  String get cardFooter => '已上架 App Store';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get consentTitle => '个人信息保护提示';

  @override
  String get consentBody =>
      '欢迎使用本应用！\n本应用完全不联网，不收集、不上传任何个人信息。孩子的名字和成绩只保存在您的手机里。相机和麦克风只在您打开录像功能时使用。\n请阅读《隐私政策》了解详细内容。点击“同意”即表示您已阅读并同意。';

  @override
  String get consentReadPolicy => '阅读《隐私政策》';

  @override
  String get consentAgree => '同意';

  @override
  String get consentDisagree => '不同意';

  @override
  String get consentDeclinedBody => '不同意《隐私政策》将无法使用本应用。';

  @override
  String get consentViewAgain => '再次查看';

  @override
  String get consentExit => '退出应用';

  @override
  String get cameraNoticeTitle => '使用相机和麦克风';

  @override
  String get cameraNoticeBody =>
      '录像功能需要使用相机和麦克风，用来录下孩子每次骑行的画面和声音。\n视频只保存在手机相册里，不会上传。\n接下来系统会询问是否允许使用相机、麦克风和相册。';

  @override
  String get cameraNoticeContinue => '继续';

  @override
  String get cameraNoticeLater => '暂不录像';

  @override
  String get rateOnAppStore => '★ 去 App Store 评分';

  @override
  String get soundCustom => '自定义';

  @override
  String get customSoundTitle => '自定义出发音';

  @override
  String get customSoundIntro =>
      '可以把你手里的音频文件（比如比赛用的出发音）设为出发音。对准最后一声信号（“哔——”等）的位置后，计时会在那一刻从0秒开始。';

  @override
  String get customSoundStep1 => '① 选择音频文件';

  @override
  String get customSoundPick => '选择文件';

  @override
  String get customSoundRepick => '换一个文件';

  @override
  String get customSoundStep2 => '② 对准信号位置';

  @override
  String get customSoundStep2Help => '点“播放”，在最后一声信号响起的瞬间点“就是现在！”。可以反复试，试几次都行。';

  @override
  String get customSoundPlay => '播放';

  @override
  String get customSoundStop => '停止';

  @override
  String get customSoundTapNow => '就是现在！';

  @override
  String customSoundGoAt(String seconds) {
    return '信号位置 $seconds 秒';
  }

  @override
  String get customSoundNotSet => '还没有对准';

  @override
  String get customSoundStep3 => '③ 确认';

  @override
  String get customSoundTestHelp => '点“确认”会播放声音，信号响起时屏幕会闪一下。如果有偏差，用 −/+ 调整。';

  @override
  String get customSoundTest => '确认';

  @override
  String get customSoundSave => '保存';

  @override
  String get customSoundUnreadable => '无法读取这个文件，请选择其他文件。';

  @override
  String get customSoundPrivacy => '音频文件只保存在这部手机里，不会上传。';

  @override
  String get customSoundChange => '更改';

  @override
  String get timerCountUp => '正计时';

  @override
  String get timerCountDown => '倒计时';

  @override
  String countdownSeconds(int seconds) {
    return '$seconds秒';
  }

  @override
  String get countdownHint => '从GO开始倒数，最后3秒“哔”声提示，到0时响结束信号。不会保存成绩。';

  @override
  String get countdownDone => '时间到！辛苦了';

  @override
  String get customSoundAutoFit => '与常用的比赛起跑音长度相同，已自动对准起跑信号的位置。请点“确认”试听后保存。';

  @override
  String get planSame => '每趟相同';

  @override
  String get planMine => '我的计划';

  @override
  String roundNth(int n) {
    return '第 $n 趟';
  }

  @override
  String get voiceCountdown => '语音倒计时';

  @override
  String get voiceOff => '关闭';

  @override
  String updateAvailable(String version) {
    return '有新版本 $version';
  }

  @override
  String get updateLater => '以后再说';

  @override
  String get updateDownload => '下载';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get appTitle => '滑步車計時器';

  @override
  String get audioPreparing => '正在準備音效…';

  @override
  String get tapToStart => '點一下開始';

  @override
  String get tapRequiredNote => '為了播放聲音，請先點一下畫面';

  @override
  String get cannotSwitchTabWhileRecording => '錄影中無法切換分頁';

  @override
  String get tabMeasure => '計時';

  @override
  String get tabPractice => '練習';

  @override
  String get tabAnalysis => '紀錄・分享';

  @override
  String get tabCourse => '賽道';

  @override
  String get tabWhistle => '哨子';

  @override
  String get cancel => '取消';

  @override
  String get delete => '刪除';

  @override
  String get save => '儲存';

  @override
  String timeSec(String time) {
    return '$time 秒';
  }

  @override
  String timeSecShort(String time) {
    return '$time秒';
  }

  @override
  String get notSelected => '未選擇';

  @override
  String videoSavedToPhotos(String album) {
    return '影片已儲存到照片（相簿「$album」）';
  }

  @override
  String get videoSavedInApp => '無法儲存到照片，已先保存在 App 內';

  @override
  String get videoSaveFailed => '影片儲存失敗';

  @override
  String get cameraStartFailed => '無法啟動相機';

  @override
  String photoAccessDenied(String app) {
    return '未允許取用照片，無法儲存影片。\n請到「設定 → $app → 照片」選擇「完整取用權限」';
  }

  @override
  String get practiceRunningStopFirst => '練習正在進行中，請先停止練習再開始';

  @override
  String get cancelled => '已中止';

  @override
  String get viewRecording => '查看錄影';

  @override
  String get registerChildFirst => '請先新增小騎士';

  @override
  String personalBest(String time) {
    return '$time 秒　刷新個人最佳！';
  }

  @override
  String recordSaved(String time) {
    return '已記錄 $time 秒！';
  }

  @override
  String get chooseChild => '選擇小騎士';

  @override
  String get rename => '修改名稱';

  @override
  String get addNewChild => '新增小騎士';

  @override
  String get change => '變更';

  @override
  String get deleteConfirmTitle => '確認刪除';

  @override
  String deleteChildMessage(String name) {
    return '要刪除 $name 嗎？\n紀錄也將無法查看。';
  }

  @override
  String get enterChildName => '輸入小騎士的名字';

  @override
  String get childNameHint => '例：小安';

  @override
  String get add => '新增';

  @override
  String get modeSolo => '個人';

  @override
  String get modeTeam => '團隊';

  @override
  String get startSound => '起跑音效';

  @override
  String get runBgm => '騎乘中音樂';

  @override
  String get recordVideo => '錄影';

  @override
  String get recordingNow => '錄影中';

  @override
  String get abort => '中止';

  @override
  String get goal => '終點！';

  @override
  String teamPlace(int rank, String time) {
    return '第$rank名 $time秒';
  }

  @override
  String get nextRace => '下一場';

  @override
  String get btOffset => '藍牙延遲';

  @override
  String get soundSilent => '無聲';

  @override
  String get soundBasic => '基本';

  @override
  String get soundFinal => '決賽';

  @override
  String get soundSemi => '準決賽';

  @override
  String get bgmNone => '無';

  @override
  String get bgmSpeed => '速度';

  @override
  String get bgmRock => '搖滾';

  @override
  String get bgm8bit => '8位元';

  @override
  String practiceVideosSaved(int count, String album) {
    return '已將 $count 段騎乘影片儲存到照片（相簿「$album」）';
  }

  @override
  String get measureRunningStopFirst => '計時正在進行中，請先結束計時再開始';

  @override
  String get intervalPractice => '間歇訓練';

  @override
  String get total => '合計';

  @override
  String get ride => '騎乘';

  @override
  String get rest => '休息';

  @override
  String get rounds => '次數';

  @override
  String get unitSec => '秒';

  @override
  String get unitTimes => '次';

  @override
  String get bgmOff => '無聲';

  @override
  String get bgmMetronome => '節拍器';

  @override
  String get bgmUpbeat => '輕快';

  @override
  String get recordEachRide => '每次騎乘都錄影';

  @override
  String get paused => '已暫停';

  @override
  String recordingSavedCount(int count) {
    return '錄影中・已存 $count 段';
  }

  @override
  String savedCount(int count) {
    return '已存 $count 段';
  }

  @override
  String get captionReady => '聽到起跑音後出發';

  @override
  String get captionLastOne => '最後一趟！';

  @override
  String captionNext(int n) {
    return '下一趟：第 $n 趟';
  }

  @override
  String captionFinished(int total) {
    return '完成 $total 趟，辛苦了！';
  }

  @override
  String get resume => '繼續';

  @override
  String get pause => '暫停';

  @override
  String speedRecordFor(String time) {
    return '$time秒 的速度紀錄';
  }

  @override
  String get maxSpeedKmh => '最高速度 (km/h)';

  @override
  String get avgSpeedKmh => '平均速度 (km/h)';

  @override
  String shareTitle(String name) {
    return '$name 今天的紀錄';
  }

  @override
  String shareLine(int n, String time) {
    return '第$n趟：$time秒';
  }

  @override
  String topSpeedValue(String v) {
    return '最高 ${v}km/h';
  }

  @override
  String avgSpeedValue(String v) {
    return '平均 ${v}km/h';
  }

  @override
  String get shareBest => '★最佳';

  @override
  String get resultsCopied => '已複製結果！';

  @override
  String get selectChild => '選擇小騎士：';

  @override
  String get todayCount => '今日次數';

  @override
  String get todayBest => '今日最佳';

  @override
  String get allTimeBest => '歷史最佳';

  @override
  String get speedRecords => '速度紀錄';

  @override
  String get bestTopSpeed => '歷史最高速度';

  @override
  String get bestAvgSpeed => '歷史最佳平均速度';

  @override
  String get todayRides => '今日騎乘紀錄';

  @override
  String get tapSwipeHint => '點一下輸入速度／滑動刪除';

  @override
  String get noRidesToday => '今天還沒有紀錄';

  @override
  String get deleteRideTitle => '刪除紀錄';

  @override
  String deleteRideMessage(String time) {
    return '要刪除 $time秒 的紀錄嗎？';
  }

  @override
  String get shareToday => '分享今日紀錄';

  @override
  String get registerChildInTimer => '請在「計時」分頁新增小騎士';

  @override
  String get courseSaved => '已儲存賽道資訊';

  @override
  String get courseTitle => '賽道設定';

  @override
  String get savedChip => '已儲存';

  @override
  String get courseIntro => '可輸入今天練習賽道的資訊（選填）';

  @override
  String get courseName => '賽道名稱';

  @override
  String get courseNameHint => '例：公園賽道';

  @override
  String get courseLength => '賽道全長（m）';

  @override
  String get firstStraight => '起跑直線長度（m）';

  @override
  String exampleNumber(int n) {
    return '例：$n';
  }

  @override
  String get curvesLabel => '彎道數：';

  @override
  String get surfaceLabel => '路面：';

  @override
  String get weatherLabel => '天氣：';

  @override
  String get surfaceAsphalt => '柏油';

  @override
  String get surfaceGrass => '草地';

  @override
  String get surfaceIndoor => '室內';

  @override
  String get surfaceGravel => '碎石';

  @override
  String get surfaceOther => '其他';

  @override
  String get weatherSunny => '晴天';

  @override
  String get weatherCloudy => '陰天';

  @override
  String get weatherRain => '雨天';

  @override
  String get weatherWindy => '有風';

  @override
  String get memo => '備註';

  @override
  String get memoHint => '可自由填寫備註';

  @override
  String get saveCourse => '儲存';

  @override
  String get pastCourses => '過去的賽道';

  @override
  String get pastCoursesNote => '可依日期查看已儲存的賽道';

  @override
  String get todayChip => '今天';

  @override
  String get noName => '（未命名）';

  @override
  String courseLengthShort(String v) {
    return '全長${v}m';
  }

  @override
  String courseStraightShort(String v) {
    return '直線${v}m';
  }

  @override
  String courseCurvesShort(int n) {
    return '$n個彎道';
  }

  @override
  String memoValue(String note) {
    return '備註：$note';
  }

  @override
  String get bgNotificationText => '計時進行中（點一下返回）';

  @override
  String get shareFooter =>
      '#滑步車計時器 #滑步車\nhttps://apps.apple.com/app/id6788356167';

  @override
  String get shareImage => '分享圖片';

  @override
  String get shareText => '文字';

  @override
  String get cardPersonalBest => '個人最佳！';

  @override
  String get cardShareButton => '分享這張圖片';

  @override
  String get cardFooter => 'App Store 上架中';

  @override
  String get privacyPolicy => '隱私權政策';

  @override
  String get consentTitle => '個人資料保護說明';

  @override
  String get consentBody =>
      '歡迎使用本應用程式！\n本應用程式完全不連網，不收集、不上傳任何個人資料。孩子的名字和成績只保存在您的手機裡。相機和麥克風只在您開啟錄影功能時使用。\n請閱讀《隱私權政策》了解詳細內容。點選「同意」即表示您已閱讀並同意。';

  @override
  String get consentReadPolicy => '閱讀《隱私權政策》';

  @override
  String get consentAgree => '同意';

  @override
  String get consentDisagree => '不同意';

  @override
  String get consentDeclinedBody => '不同意《隱私權政策》將無法使用本應用程式。';

  @override
  String get consentViewAgain => '再次查看';

  @override
  String get consentExit => '離開應用程式';

  @override
  String get cameraNoticeTitle => '使用相機和麥克風';

  @override
  String get cameraNoticeBody =>
      '錄影功能需要使用相機和麥克風，用來錄下孩子每次騎乘的畫面和聲音。\n影片只保存在手機相簿裡，不會上傳。\n接下來系統會詢問是否允許使用相機、麥克風和相簿。';

  @override
  String get cameraNoticeContinue => '繼續';

  @override
  String get cameraNoticeLater => '暫不錄影';

  @override
  String get rateOnAppStore => '★ 到 App Store 評分';

  @override
  String get soundCustom => '自訂';

  @override
  String get customSoundTitle => '自訂起跑音效';

  @override
  String get customSoundIntro =>
      '可以把你手邊的音檔（例如比賽用的起跑音樂）設為起跑音效。對準最後一聲信號（「嗶——」等）的位置後，計時會在那一刻從0秒開始。';

  @override
  String get customSoundStep1 => '① 選擇音檔';

  @override
  String get customSoundPick => '選擇檔案';

  @override
  String get customSoundRepick => '換一個檔案';

  @override
  String get customSoundStep2 => '② 對準信號位置';

  @override
  String get customSoundStep2Help => '按「播放」，在最後一聲信號響起的瞬間按「就是現在！」。可以重試很多次。';

  @override
  String get customSoundPlay => '播放';

  @override
  String get customSoundStop => '停止';

  @override
  String get customSoundTapNow => '就是現在！';

  @override
  String customSoundGoAt(String seconds) {
    return '信號位置 $seconds 秒';
  }

  @override
  String get customSoundNotSet => '還沒有對準';

  @override
  String get customSoundStep3 => '③ 確認';

  @override
  String get customSoundTestHelp => '按「確認」會播放聲音，信號響起時畫面會閃一下。如果有偏差，用 −/+ 調整。';

  @override
  String get customSoundTest => '確認';

  @override
  String get customSoundSave => '儲存';

  @override
  String get customSoundUnreadable => '無法讀取這個檔案，請選擇其他檔案。';

  @override
  String get customSoundPrivacy => '音檔只會存在這支手機裡，不會上傳。';

  @override
  String get customSoundChange => '變更';

  @override
  String get timerCountUp => '正計時';

  @override
  String get timerCountDown => '倒數計時';

  @override
  String countdownSeconds(int seconds) {
    return '$seconds秒';
  }

  @override
  String get countdownHint => '從GO開始倒數，最後3秒「嗶」聲提示，到0時響起結束信號。不會儲存成績。';

  @override
  String get countdownDone => '時間到！辛苦了';

  @override
  String get customSoundAutoFit => '與常用的比賽起跑音長度相同，已自動對準起跑信號的位置。請按「確認」試聽後儲存。';

  @override
  String get planSame => '每趟相同';

  @override
  String get planMine => '我的計畫';

  @override
  String roundNth(int n) {
    return '第 $n 趟';
  }

  @override
  String get voiceCountdown => '語音倒數';

  @override
  String get voiceOff => '關閉';

  @override
  String updateAvailable(String version) {
    return '有新版本 $version';
  }

  @override
  String get updateLater => '以後再說';

  @override
  String get updateDownload => '下載';
}
