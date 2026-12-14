// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'ランバイクタイマー';

  @override
  String get audioPreparing => '音声を準備中...';

  @override
  String get tapToStart => 'タップして開始';

  @override
  String get tapRequiredNote => '音を鳴らすために、最初に1回タップが必要です';

  @override
  String get cannotSwitchTabWhileRecording => '録画中はタブを切り替えられません';

  @override
  String get tabMeasure => '計測';

  @override
  String get tabPractice => '練習';

  @override
  String get tabAnalysis => '解析・共有';

  @override
  String get tabCourse => 'コース設定';

  @override
  String get tabWhistle => 'ホイッスル';

  @override
  String get cancel => 'キャンセル';

  @override
  String get delete => '削除';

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
  String get notSelected => '未選択';

  @override
  String videoSavedToPhotos(String album) {
    return '動画を写真アプリに保存しました（アルバム「$album」）';
  }

  @override
  String get videoSavedInApp => '写真アプリに保存できなかったため、アプリ内に退避しました';

  @override
  String get videoSaveFailed => '動画の保存に失敗しました';

  @override
  String get cameraStartFailed => 'カメラを起動できませんでした';

  @override
  String photoAccessDenied(String app) {
    return '写真へのアクセスが許可されていないため、写真アプリに保存できませんでした。\n設定 → $app → 写真 を「フルアクセス」にしてください';
  }

  @override
  String get practiceRunningStopFirst => '練習タブが実行中です。練習を止めてからスタートしてください';

  @override
  String get cancelled => '中止しました';

  @override
  String get viewRecording => '録画を確認';

  @override
  String get registerChildFirst => '先に子どもを登録してください';

  @override
  String personalBest(String time) {
    return '$time 秒　自己ベスト更新！';
  }

  @override
  String recordSaved(String time) {
    return '$time 秒 を記録しました！';
  }

  @override
  String get chooseChild => '子どもを選ぶ';

  @override
  String get rename => '名前を変更';

  @override
  String get addNewChild => '新しい子どもを追加';

  @override
  String get change => '変更';

  @override
  String get deleteConfirmTitle => '削除の確認';

  @override
  String deleteChildMessage(String name) {
    return '$name を削除しますか？\n記録データも見られなくなります。';
  }

  @override
  String get enterChildName => '子どもの名前を入力';

  @override
  String get childNameHint => '例: ゆうた';

  @override
  String get add => '追加';

  @override
  String get modeSolo => '個人';

  @override
  String get modeTeam => 'チーム';

  @override
  String get startSound => 'スタート音';

  @override
  String get runBgm => '走行中BGM';

  @override
  String get recordVideo => '録画';

  @override
  String get recordingNow => '録画中';

  @override
  String get abort => '中止';

  @override
  String get goal => 'ゴール！';

  @override
  String teamPlace(int rank, String time) {
    return '$rank着 $time秒';
  }

  @override
  String get nextRace => '次のレースへ';

  @override
  String get btOffset => 'BT補正';

  @override
  String get soundSilent => 'サイレント';

  @override
  String get soundBasic => '基本';

  @override
  String get soundFinal => '決勝';

  @override
  String get soundSemi => '準決勝';

  @override
  String get bgmNone => 'なし';

  @override
  String get bgmSpeed => 'スピード';

  @override
  String get bgmRock => 'ロック';

  @override
  String get bgm8bit => '8ビット';

  @override
  String practiceVideosSaved(int count, String album) {
    return '走りの動画を$count本、写真アプリに保存しました（アルバム「$album」）';
  }

  @override
  String get measureRunningStopFirst => '計測タブが実行中です。計測を終えてからスタートしてください';

  @override
  String get intervalPractice => 'インターバル練習';

  @override
  String get total => '合計';

  @override
  String get ride => '走る';

  @override
  String get rest => '休む';

  @override
  String get rounds => '回数';

  @override
  String get unitSec => '秒';

  @override
  String get unitTimes => '回';

  @override
  String get bgmOff => '無音';

  @override
  String get bgmMetronome => 'メトロノーム';

  @override
  String get bgmUpbeat => 'アップテンポ';

  @override
  String get recordEachRide => '走るたびに録画';

  @override
  String get paused => '一時停止中';

  @override
  String recordingSavedCount(int count) {
    return '録画中 ・ 保存 $count本';
  }

  @override
  String savedCount(int count) {
    return '保存 $count本';
  }

  @override
  String get captionReady => 'スタート音のあとに走り出す';

  @override
  String get captionLastOne => 'ラスト1本！';

  @override
  String captionNext(int n) {
    return 'つぎは $n本目';
  }

  @override
  String captionFinished(int total) {
    return '$total本 おつかれさま！';
  }

  @override
  String get resume => '再開';

  @override
  String get pause => '一時停止';

  @override
  String speedRecordFor(String time) {
    return '$time秒 のスピード記録';
  }

  @override
  String get maxSpeedKmh => '最高速度 (km/h)';

  @override
  String get avgSpeedKmh => '平均速度 (km/h)';

  @override
  String shareTitle(String name) {
    return '$name の今日の記録';
  }

  @override
  String shareLine(int n, String time) {
    return '$n本目: $time秒';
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
  String get shareBest => '★ベスト';

  @override
  String get resultsCopied => '結果をコピーしました！';

  @override
  String get selectChild => '子どもを選択:';

  @override
  String get todayCount => '今日の本数';

  @override
  String get todayBest => '今日のベスト';

  @override
  String get allTimeBest => '歴代ベスト';

  @override
  String get speedRecords => 'スピード記録';

  @override
  String get bestTopSpeed => '歴代 最高速度';

  @override
  String get bestAvgSpeed => '歴代 平均速度ベスト';

  @override
  String get todayRides => '今日の走行一覧';

  @override
  String get tapSwipeHint => 'タップで速度入力 / スワイプで削除';

  @override
  String get noRidesToday => 'まだ今日の記録がありません';

  @override
  String get deleteRideTitle => '記録を削除';

  @override
  String deleteRideMessage(String time) {
    return '$time秒 の記録を削除しますか？';
  }

  @override
  String get shareToday => '今日の記録をシェア';

  @override
  String get registerChildInTimer => '計測タブで子どもを登録してください';

  @override
  String get courseSaved => 'コース情報を保存しました';

  @override
  String get courseTitle => 'コース設定';

  @override
  String get savedChip => '保存済み';

  @override
  String get courseIntro => '今日の練習コースの情報を入力できます（任意）';

  @override
  String get courseName => 'コース名';

  @override
  String get courseNameHint => '例: いつもの公園コース';

  @override
  String get courseLength => 'コース全長（m）';

  @override
  String get firstStraight => '初回直線の長さ（m）';

  @override
  String exampleNumber(int n) {
    return '例: $n';
  }

  @override
  String get curvesLabel => 'カーブ数:';

  @override
  String get surfaceLabel => '路面:';

  @override
  String get weatherLabel => '天気:';

  @override
  String get surfaceAsphalt => 'アスファルト';

  @override
  String get surfaceGrass => '芝生';

  @override
  String get surfaceIndoor => '室内';

  @override
  String get surfaceGravel => '砂利';

  @override
  String get surfaceOther => 'その他';

  @override
  String get weatherSunny => '晴れ';

  @override
  String get weatherCloudy => 'くもり';

  @override
  String get weatherRain => '雨';

  @override
  String get weatherWindy => '風あり';

  @override
  String get memo => 'メモ';

  @override
  String get memoHint => '自由にメモを書けます';

  @override
  String get saveCourse => '保存する';

  @override
  String get pastCourses => '過去のコース';

  @override
  String get pastCoursesNote => '保存したコース情報を日付ごとに見直せます';

  @override
  String get todayChip => '今日';

  @override
  String get noName => '（名前なし）';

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
    return 'カーブ$n';
  }

  @override
  String memoValue(String note) {
    return 'メモ: $note';
  }

  @override
  String get bgNotificationText => 'タイマーが動いています（タップで戻る）';

  @override
  String get shareFooter =>
      '#ランバイクタイマー #ランバイク\nhttps://apps.apple.com/app/id6788356167';

  @override
  String get shareImage => '画像でシェア';

  @override
  String get shareText => 'テキスト';

  @override
  String get cardPersonalBest => '自己ベスト！';

  @override
  String get cardShareButton => 'この画像をシェア';

  @override
  String get cardFooter => 'App Store で配信中';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get consentTitle => '個人情報の取り扱いについて';

  @override
  String get consentBody =>
      'ご利用ありがとうございます。\nこのアプリはインターネットに一切つながず、個人情報を集めたり送ったりしません。お子さまの名前とタイムは、お使いのスマホの中だけに保存されます。カメラとマイクは、録画をオンにしたときだけ使います。\nくわしくはプライバシーポリシーをお読みください。「同意する」を押すと、読んで同意したものとします。';

  @override
  String get consentReadPolicy => 'プライバシーポリシーを読む';

  @override
  String get consentAgree => '同意する';

  @override
  String get consentDisagree => '同意しない';

  @override
  String get consentDeclinedBody => 'プライバシーポリシーに同意いただけない場合、このアプリは使えません。';

  @override
  String get consentViewAgain => 'もう一度見る';

  @override
  String get consentExit => 'アプリを終了';

  @override
  String get cameraNoticeTitle => 'カメラとマイクの利用';

  @override
  String get cameraNoticeBody =>
      '録画では、お子さまが走るたびに映像と音を残すため、カメラとマイクを使います。\n動画はスマホの写真（アルバム）にだけ保存され、外に送られることはありません。\nこのあと、カメラ・マイク・写真の許可を求める画面が出ます。';

  @override
  String get cameraNoticeContinue => '続ける';

  @override
  String get cameraNoticeLater => '今は録画しない';

  @override
  String get rateOnAppStore => '★ App Store で評価する';

  @override
  String get soundCustom => '自分の音';

  @override
  String get customSoundTitle => '自分のスタート音';

  @override
  String get customSoundIntro =>
      '大会で使っている音など、お手持ちの音のファイルをスタート音にできます。最後の合図（「ポーン」など）の位置を合わせると、その瞬間からタイムが0秒で始まります。';

  @override
  String get customSoundStep1 => '① 音のファイルを選ぶ';

  @override
  String get customSoundPick => 'ファイルを選ぶ';

  @override
  String get customSoundRepick => '別のファイルにする';

  @override
  String get customSoundStep2 => '② 合図の位置を合わせる';

  @override
  String get customSoundStep2Help =>
      '「鳴らす」を押して、最後の合図が鳴った瞬間に「今！」を押してください。何回やり直しても大丈夫です。';

  @override
  String get customSoundPlay => '鳴らす';

  @override
  String get customSoundStop => '止める';

  @override
  String get customSoundTapNow => '今！';

  @override
  String customSoundGoAt(String seconds) {
    return '合図の位置 $seconds 秒';
  }

  @override
  String get customSoundNotSet => 'まだ合わせていません';

  @override
  String get customSoundStep3 => '③ 確かめる';

  @override
  String get customSoundTestHelp =>
      '「確かめる」を押すと音が鳴り、合図の瞬間に画面が光ります。ずれていたら −/＋ で直してください。';

  @override
  String get customSoundTest => '確かめる';

  @override
  String get customSoundSave => '保存する';

  @override
  String get customSoundUnreadable => 'このファイルは読み込めませんでした。別のファイルを選んでください。';

  @override
  String get customSoundPrivacy => '音のファイルはこのスマホの中だけに保存され、外に送られることはありません。';

  @override
  String get customSoundChange => '変更';

  @override
  String get timerCountUp => 'カウントアップ';

  @override
  String get timerCountDown => 'カウントダウン';

  @override
  String countdownSeconds(int seconds) {
    return '$seconds秒';
  }

  @override
  String get countdownHint => 'GOの瞬間から数え始め、残り3秒でピッ、0で終わりの合図が鳴ります。記録には残りません。';

  @override
  String get countdownDone => '時間です！おつかれさま';

  @override
  String get customSoundAutoFit =>
      'よく使われている大会のスタート音と同じ長さなので、合図の位置を自動で合わせました。「確かめる」で確認して保存してください。';

  @override
  String get planSame => 'いつも同じ';

  @override
  String get planMine => '自分のメニュー';

  @override
  String roundNth(int n) {
    return '$n本目';
  }

  @override
  String get voiceCountdown => '読み上げ';

  @override
  String get voiceOff => 'なし';

  @override
  String updateAvailable(String version) {
    return '新しい版 $version があります';
  }

  @override
  String get updateLater => 'あとで';

  @override
  String get updateDownload => 'ダウンロード';
}
