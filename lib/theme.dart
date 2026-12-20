import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'l10n/app_language.dart';

/// ユーザーが選べるテーマカラー（屋外でも読みやすい高コントラスト5色）
enum ThemeAccent {
  volt(
    key: 'volt',
    color: Color(0xFFC8F23A),
    deepColor: Color(0xFF1B7A43),
    onColor: Color(0xFF0F1512),
    softTint: Color(0xFFEEF7C8),
  ),
  red(
    key: 'red',
    color: Color(0xFFFF4B3E),
    deepColor: Color(0xFFC62828),
    onColor: Colors.white,
    softTint: Color(0xFFFFE5E3),
  ),
  blue(
    key: 'blue',
    color: Color(0xFF38C6FF),
    deepColor: Color(0xFF026AA7),
    onColor: Color(0xFF0F1512),
    softTint: Color(0xFFDEF4FF),
  ),
  orange(
    key: 'orange',
    color: Color(0xFFFF8A2B),
    deepColor: Color(0xFFC2410C),
    onColor: Color(0xFF0F1512),
    softTint: Color(0xFFFFECD9),
  ),
  pink(
    key: 'pink',
    color: Color(0xFFFF66B2),
    deepColor: Color(0xFFBE185D),
    onColor: Color(0xFF0F1512),
    softTint: Color(0xFFFFE3F1),
  );

  final String key;
  final Color color;
  final Color deepColor;
  final Color onColor;
  final Color softTint;

  const ThemeAccent({
    required this.key,
    required this.color,
    required this.deepColor,
    required this.onColor,
    required this.softTint,
  });

  static ThemeAccent byKey(String? key) {
    for (final a in values) {
      if (a.key == key) return a;
    }
    return ThemeAccent.volt;
  }
}

/// アプリ全体のテーマ定義
/// 色・角丸・ボタン・文字のスタイルはすべてここに集約する。
///
/// デザインの考え方（v1.1〜）:
/// ・屋外の日なたでも読めるよう、「墨色 × 紙色 × アクセントカラー」の強いコントラストだけで組む
/// ・影・グラデーション・光の粒などの飾りは使わない。色の面と大きな数字で状態を伝える
/// ・数字と英字見出しは、スポーツ計時で使われる細身の斜体（Barlow Condensed）
class AppTheme {
  AppTheme._(); // インスタンス化させない

  static const _prefKey = 'theme_accent_key';

  /// 選択中のテーマカラー（変更するとアプリ全体が即座に切り替わる）
  static final ValueNotifier<ThemeAccent> accent =
      ValueNotifier<ThemeAccent>(ThemeAccent.volt);

  /// 保存されたテーマカラーを読み込む（起動時に1回呼ぶ）
  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      accent.value = ThemeAccent.byKey(prefs.getString(_prefKey));
    } catch (_) {
      // 読み込み失敗時はデフォルト（ボルト）のまま
    }
  }

  /// テーマカラーを変更して保存する
  static Future<void> setAccent(ThemeAccent next) async {
    accent.value = next;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, next.key);
    } catch (_) {}
  }

  /// 墨色（わずかに緑がかった黒）。文字・主要ボタン・休憩中の背景
  static const Color ink = Color(0xFF0F1512);

  /// 紙色（設定画面などの背景）
  static const Color paper = Color(0xFFF4F5EF);

  /// アクセントカラー（初期値は黄緑）。走行中の背景・選択中の印
  static Color get volt => accent.value.color;

  /// アクセントカラーの上に乗せる文字色（黄緑は黒、赤は白など見やすい色）
  static Color get onVolt => accent.value.onColor;

  /// 白地の上でうっすら敷くハイライト色（今日ベストの行など）
  static Color get voltSoft => accent.value.softTint;

  /// ラスト3秒の警告色
  static const Color signal = Color(0xFFFF5A1F);

  /// 罫線・枠線
  static const Color line = Color(0xFFD9DCD0);

  /// 補助テキスト（ラベル・注記）
  static const Color muted = Color(0xFF687065);

  /// 白地の上で使う濃いアクセント色（自己ベストなど「良い結果」の文字色）
  static Color get deepGreen => accent.value.deepColor;

  /// 録画中・削除などの赤
  static const Color goRed = Color(0xFFE5342A);
  static const Color recordRed = goRed;

  /// 本文のフォント: 日本語のときは Noto Sans JP、ほかの言語は端末の標準フォント
  /// （タイ語・韓国語・繁体字が、その国の人に見慣れた字形で出るように）
  static String? get bodyFont =>
      bodyFontOverride ?? (AppLanguage.isJapanese ? 'Noto Sans JP' : null);

  /// スクリーンショット撮影（テスト）用: 本文フォントを差し替える
  static String? bodyFontOverride;
  static List<String>? bodyFallbackOverride;

  /// 英字用フォントに無い文字（日本語など）を描くときの代わりのフォント
  static List<String> get _displayFallback => [
        ?bodyFontOverride,
        'Noto Sans JP',
      ];

  /// 数字・英字見出し用フォント
  static const String displayFont = 'Barlow Condensed';

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF55701F),
    ).copyWith(
      primary: ink,
      onPrimary: Colors.white,
      secondary: volt,
      onSecondary: onVolt,
      surface: paper,
      onSurface: ink,
      surfaceTint: Colors.transparent,
      outline: const Color(0xFFAEB3A4),
      outlineVariant: line,
      error: goRed,
    );

    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: bodyFont,
      fontFamilyFallback: bodyFallbackOverride,
      scaffoldBackgroundColor: paper,

      // メインボタン: 墨色ベタ・影なし
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ink,
          foregroundColor: Colors.white,
          disabledBackgroundColor: line,
          disabledForegroundColor: muted,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: bodyFont,
          ),
        ),
      ),

      // 枠線ボタン
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: const BorderSide(color: ink, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: bodyFont,
          ),
        ),
      ),

      // 選択チップ（コース設定の路面・天気など）
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: volt,
        checkmarkColor: ink,
        side: const BorderSide(color: line),
        labelStyle: TextStyle(color: ink, fontFamily: bodyFont),
        secondaryLabelStyle:
            TextStyle(color: ink, fontFamily: bodyFont),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),

      // カード: 白地 + 細い枠線（影なし）
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: line),
        ),
      ),

      // スイッチ: ONは墨色の土台に黄緑のつまみ
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>((states) {
          return states.contains(WidgetState.selected) ? volt : null;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color?>((states) {
          return states.contains(WidgetState.selected) ? ink : null;
        }),
      ),

      dividerTheme: const DividerThemeData(color: line, thickness: 1),

      // お知らせバー（「記録しました」など）
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: TextStyle(
          color: Colors.white,
          fontFamily: bodyFont,
          fontSize: 14,
        ),
        actionTextColor: volt,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      // 下タブバー（白地。選択中は黄緑の座布団）
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: volt,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            color: selected ? ink : muted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? ink : muted);
        }),
      ),
    );
  }

  /// タイマー表示用の数字スタイル（細身の斜体 + 等幅数字）
  static TextStyle timerStyle({
    required double fontSize,
    Color? color,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      fontStyle: FontStyle.italic,
      fontFamily: displayFont,
      fontFamilyFallback: _displayFallback,
      fontFeatures: const [FontFeature.tabularFigures()],
      height: 1.0,
      color: color,
    );
  }

  /// 英字見出し（READY / GO / REST / FINISH など）用の表示スタイル
  static TextStyle displayStyle({
    required double fontSize,
    Color color = ink,
    double letterSpacing = 1,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      fontStyle: FontStyle.italic,
      fontFamily: displayFont,
      fontFamilyFallback: _displayFallback,
      height: 1.0,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  /// 小さな英字ラベル（ROUND 3/8 など）用のスタイル
  static TextStyle labelStyle({
    double fontSize = 15,
    Color color = ink,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      fontFamily: displayFont,
      fontFamilyFallback: _displayFallback,
      height: 1.0,
      color: color,
      letterSpacing: 1.5,
    );
  }
}
