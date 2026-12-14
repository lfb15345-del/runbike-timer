// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Runbike Timer';

  @override
  String get audioPreparing => 'Preparing sounds...';

  @override
  String get tapToStart => 'Tap to start';

  @override
  String get tapRequiredNote => 'Tap once first so the app can play sounds';

  @override
  String get cannotSwitchTabWhileRecording =>
      'You can\'t switch tabs while recording';

  @override
  String get tabMeasure => 'Timer';

  @override
  String get tabPractice => 'Practice';

  @override
  String get tabAnalysis => 'Results';

  @override
  String get tabCourse => 'Course';

  @override
  String get tabWhistle => 'Whistle';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String timeSec(String time) {
    return '$time s';
  }

  @override
  String timeSecShort(String time) {
    return '${time}s';
  }

  @override
  String get notSelected => 'Not selected';

  @override
  String videoSavedToPhotos(String album) {
    return 'Video saved to Photos (album \"$album\")';
  }

  @override
  String get videoSavedInApp =>
      'Couldn\'t save to Photos, so the video was kept inside the app';

  @override
  String get videoSaveFailed => 'Couldn\'t save the video';

  @override
  String get cameraStartFailed => 'Couldn\'t start the camera';

  @override
  String photoAccessDenied(String app) {
    return 'The video couldn\'t be saved because photo access isn\'t allowed.\nGo to Settings → $app → Photos and choose \"Full Access\".';
  }

  @override
  String get practiceRunningStopFirst =>
      'Practice is running. Stop it before starting the timer.';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get viewRecording => 'View video';

  @override
  String get registerChildFirst => 'Please add a rider first';

  @override
  String personalBest(String time) {
    return '$time s — New personal best!';
  }

  @override
  String recordSaved(String time) {
    return 'Saved $time s!';
  }

  @override
  String get chooseChild => 'Choose rider';

  @override
  String get rename => 'Rename';

  @override
  String get addNewChild => 'Add a new rider';

  @override
  String get change => 'Change';

  @override
  String get deleteConfirmTitle => 'Delete?';

  @override
  String deleteChildMessage(String name) {
    return 'Delete $name?\nTheir rides will no longer be shown.';
  }

  @override
  String get enterChildName => 'Enter rider\'s name';

  @override
  String get childNameHint => 'e.g. Alex';

  @override
  String get add => 'Add';

  @override
  String get modeSolo => 'Solo';

  @override
  String get modeTeam => 'Team';

  @override
  String get startSound => 'Start sound';

  @override
  String get runBgm => 'Music while riding';

  @override
  String get recordVideo => 'Record video';

  @override
  String get recordingNow => 'Recording';

  @override
  String get abort => 'Stop';

  @override
  String get goal => 'FINISH!';

  @override
  String teamPlace(int rank, String time) {
    return '#$rank  ${time}s';
  }

  @override
  String get nextRace => 'Next race';

  @override
  String get btOffset => 'BT delay';

  @override
  String get soundSilent => 'Silent';

  @override
  String get soundBasic => 'Basic';

  @override
  String get soundFinal => 'Final';

  @override
  String get soundSemi => 'Semi-final';

  @override
  String get bgmNone => 'None';

  @override
  String get bgmSpeed => 'Speed';

  @override
  String get bgmRock => 'Rock';

  @override
  String get bgm8bit => '8-bit';

  @override
  String practiceVideosSaved(int count, String album) {
    return 'Saved $count ride videos to Photos (album \"$album\")';
  }

  @override
  String get measureRunningStopFirst =>
      'The timer is running. Finish it before starting practice.';

  @override
  String get intervalPractice => 'Interval training';

  @override
  String get total => 'Total';

  @override
  String get ride => 'Ride';

  @override
  String get rest => 'Rest';

  @override
  String get rounds => 'Rounds';

  @override
  String get unitSec => 's';

  @override
  String get unitTimes => 'x';

  @override
  String get bgmOff => 'Off';

  @override
  String get bgmMetronome => 'Metronome';

  @override
  String get bgmUpbeat => 'Upbeat';

  @override
  String get recordEachRide => 'Record each ride';

  @override
  String get paused => 'Paused';

  @override
  String recordingSavedCount(int count) {
    return 'Recording · $count saved';
  }

  @override
  String savedCount(int count) {
    return '$count saved';
  }

  @override
  String get captionReady => 'Go after the start signal';

  @override
  String get captionLastOne => 'Last one!';

  @override
  String captionNext(int n) {
    return 'Next: ride $n';
  }

  @override
  String captionFinished(int total) {
    return '$total rides done. Great job!';
  }

  @override
  String get resume => 'Resume';

  @override
  String get pause => 'Pause';

  @override
  String speedRecordFor(String time) {
    return 'Speed for the ${time}s ride';
  }

  @override
  String get maxSpeedKmh => 'Top speed (km/h)';

  @override
  String get avgSpeedKmh => 'Average speed (km/h)';

  @override
  String shareTitle(String name) {
    return '$name\'s rides today';
  }

  @override
  String shareLine(int n, String time) {
    return 'Ride $n: ${time}s';
  }

  @override
  String topSpeedValue(String v) {
    return 'Top $v km/h';
  }

  @override
  String avgSpeedValue(String v) {
    return 'Avg $v km/h';
  }

  @override
  String get shareBest => '★Best';

  @override
  String get resultsCopied => 'Results copied!';

  @override
  String get selectChild => 'Rider:';

  @override
  String get todayCount => 'Rides today';

  @override
  String get todayBest => 'Today\'s best';

  @override
  String get allTimeBest => 'All-time best';

  @override
  String get speedRecords => 'Speed records';

  @override
  String get bestTopSpeed => 'Best top speed';

  @override
  String get bestAvgSpeed => 'Best average speed';

  @override
  String get todayRides => 'Today\'s rides';

  @override
  String get tapSwipeHint => 'Tap to add speed / swipe to delete';

  @override
  String get noRidesToday => 'No rides yet today';

  @override
  String get deleteRideTitle => 'Delete ride';

  @override
  String deleteRideMessage(String time) {
    return 'Delete the ${time}s ride?';
  }

  @override
  String get shareToday => 'Share today\'s rides';

  @override
  String get registerChildInTimer => 'Add a rider in the Timer tab';

  @override
  String get courseSaved => 'Course saved';

  @override
  String get courseTitle => 'Course';

  @override
  String get savedChip => 'Saved';

  @override
  String get courseIntro => 'Optional: note today\'s course';

  @override
  String get courseName => 'Course name';

  @override
  String get courseNameHint => 'e.g. Park loop';

  @override
  String get courseLength => 'Length (m)';

  @override
  String get firstStraight => 'First straight (m)';

  @override
  String exampleNumber(int n) {
    return 'e.g. $n';
  }

  @override
  String get curvesLabel => 'Curves:';

  @override
  String get surfaceLabel => 'Surface:';

  @override
  String get weatherLabel => 'Weather:';

  @override
  String get surfaceAsphalt => 'Asphalt';

  @override
  String get surfaceGrass => 'Grass';

  @override
  String get surfaceIndoor => 'Indoor';

  @override
  String get surfaceGravel => 'Gravel';

  @override
  String get surfaceOther => 'Other';

  @override
  String get weatherSunny => 'Sunny';

  @override
  String get weatherCloudy => 'Cloudy';

  @override
  String get weatherRain => 'Rain';

  @override
  String get weatherWindy => 'Windy';

  @override
  String get memo => 'Notes';

  @override
  String get memoHint => 'Write anything you like';

  @override
  String get saveCourse => 'Save';

  @override
  String get pastCourses => 'Past courses';

  @override
  String get pastCoursesNote => 'Review saved courses by date';

  @override
  String get todayChip => 'Today';

  @override
  String get noName => '(No name)';

  @override
  String courseLengthShort(String v) {
    return '$v m long';
  }

  @override
  String courseStraightShort(String v) {
    return 'straight $v m';
  }

  @override
  String courseCurvesShort(int n) {
    return '$n curves';
  }

  @override
  String memoValue(String note) {
    return 'Notes: $note';
  }

  @override
  String get bgNotificationText => 'Timer is running (tap to return)';

  @override
  String get shareFooter =>
      '#RunbikeTimer #balancebike\nhttps://apps.apple.com/app/id6788356167';

  @override
  String get shareImage => 'Share image';

  @override
  String get shareText => 'Text';

  @override
  String get cardPersonalBest => 'Personal best!';

  @override
  String get cardShareButton => 'Share this image';

  @override
  String get cardFooter => 'Available on the App Store';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get consentTitle => 'About your privacy';

  @override
  String get consentBody =>
      'Thanks for using this app!\nThis app never connects to the internet and does not collect or send any personal data. Your child\'s name and times are stored only on your phone. The camera and microphone are used only when you turn on recording.\nPlease read the Privacy Policy for details. Tapping \"Agree\" means you have read and agree to it.';

  @override
  String get consentReadPolicy => 'Read the Privacy Policy';

  @override
  String get consentAgree => 'Agree';

  @override
  String get consentDisagree => 'Disagree';

  @override
  String get consentDeclinedBody =>
      'You can\'t use this app without agreeing to the Privacy Policy.';

  @override
  String get consentViewAgain => 'View again';

  @override
  String get consentExit => 'Exit app';

  @override
  String get cameraNoticeTitle => 'Camera and microphone';

  @override
  String get cameraNoticeBody =>
      'Recording uses the camera and microphone to capture the video and sound of each run.\nVideos are saved only to your phone\'s photo gallery and are never uploaded.\nNext, your phone will ask for permission to use the camera, microphone and photos.';

  @override
  String get cameraNoticeContinue => 'Continue';

  @override
  String get cameraNoticeLater => 'Not now';

  @override
  String get rateOnAppStore => '★ Rate us on the App Store';

  @override
  String get soundCustom => 'My sound';

  @override
  String get customSoundTitle => 'My start sound';

  @override
  String get customSoundIntro =>
      'Use your own sound file as the start sound, such as the one used at your races. Set where the final signal (the last beep) is, and the timer starts at 0 at that exact moment.';

  @override
  String get customSoundStep1 => '① Choose a sound file';

  @override
  String get customSoundPick => 'Choose file';

  @override
  String get customSoundRepick => 'Choose another file';

  @override
  String get customSoundStep2 => '② Set the start signal';

  @override
  String get customSoundStep2Help =>
      'Tap \"Play\", then tap \"Now!\" the moment the final signal sounds. You can try as many times as you like.';

  @override
  String get customSoundPlay => 'Play';

  @override
  String get customSoundStop => 'Stop';

  @override
  String get customSoundTapNow => 'Now!';

  @override
  String customSoundGoAt(String seconds) {
    return 'Signal at $seconds s';
  }

  @override
  String get customSoundNotSet => 'Not set yet';

  @override
  String get customSoundStep3 => '③ Check it';

  @override
  String get customSoundTestHelp =>
      'Tap \"Check\" to play the sound; the screen flashes at the signal. If it\'s off, adjust with − / +.';

  @override
  String get customSoundTest => 'Check';

  @override
  String get customSoundSave => 'Save';

  @override
  String get customSoundUnreadable =>
      'This file couldn\'t be read. Please choose a different file.';

  @override
  String get customSoundPrivacy =>
      'The sound file is stored only on this phone and is never uploaded.';

  @override
  String get customSoundChange => 'Change';

  @override
  String get timerCountUp => 'Count up';

  @override
  String get timerCountDown => 'Countdown';

  @override
  String countdownSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String get countdownHint =>
      'Starts at GO. Beeps in the last 3 seconds and sounds the end signal at 0. Not saved as a record.';

  @override
  String get countdownDone => 'Time\'s up! Nice work';

  @override
  String get customSoundAutoFit =>
      'This matches a common race start sound, so the signal point was set automatically. Tap \"Check\" to confirm, then save.';

  @override
  String get planSame => 'Same every ride';

  @override
  String get planMine => 'My plan';

  @override
  String roundNth(int n) {
    return 'Ride $n';
  }

  @override
  String get voiceCountdown => 'Voice countdown';

  @override
  String get voiceOff => 'Off';

  @override
  String updateAvailable(String version) {
    return 'New version $version is available';
  }

  @override
  String get updateLater => 'Later';

  @override
  String get updateDownload => 'Download';
}
