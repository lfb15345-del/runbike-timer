import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../constants/store_config.dart';
import '../huawei/privacy_policy_screen.dart';
import '../theme.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../widgets/select_pill.dart';

/// コース設定タブ
class CourseScreen extends StatefulWidget {
  const CourseScreen({super.key});

  @override
  State<CourseScreen> createState() => _CourseScreenState();
}

class _CourseScreenState extends State<CourseScreen> {
  final _nameController = TextEditingController();
  final _lengthController = TextEditingController();
  final _straightController = TextEditingController();
  final _noteController = TextEditingController();

  int _curveCount = 0;
  String _surface = 'アスファルト';
  String _weather = '晴れ';

  final _surfaces = ['アスファルト', '芝生', '室内', '砂利', 'その他'];
  final _weathers = ['晴れ', 'くもり', '雨', '風あり'];

  bool _saved = false;

  /// 画面の文字（端末の言語に合わせた翻訳）
  AppLocalizations get l => AppLocalizations.of(context);

  // 過去に保存したコースの一覧（新しい日付順）
  List<Map<String, dynamic>> _pastCourses = [];

  @override
  void initState() {
    super.initState();
    _loadTodayCourse();
    _loadPastCourses();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _lengthController.dispose();
    _straightController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  /// 今日のコース情報があれば読み込む
  Future<void> _loadTodayCourse() async {
    final course = await DatabaseService.getTodayCourse();
    if (course != null) {
      setState(() {
        _nameController.text = course['name'] ?? '';
        _lengthController.text = course['length_m']?.toString() ?? '';
        _straightController.text = course['first_straight_m']?.toString() ?? '';
        _curveCount = course['curve_count'] ?? 0;
        _surface = course['surface'] ?? 'アスファルト';
        _weather = course['weather'] ?? '晴れ';
        _noteController.text = course['note'] ?? '';
        _saved = true;
      });
    }
  }

  /// 過去のコース一覧を読み込む
  Future<void> _loadPastCourses() async {
    final courses = await DatabaseService.getAllCourses();
    if (mounted) {
      setState(() => _pastCourses = courses);
    }
  }

  /// 保存
  Future<void> _save() async {
    await DatabaseService.saveCourse(
      name: _nameController.text.isNotEmpty ? _nameController.text : null,
      lengthM: double.tryParse(_lengthController.text),
      firstStraightM: double.tryParse(_straightController.text),
      curveCount: _curveCount,
      surface: _surface,
      weather: _weather,
      note: _noteController.text.isNotEmpty ? _noteController.text : null,
    );

    setState(() => _saved = true);
    _loadPastCourses(); // 一覧も最新化

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(l.courseSaved),
            duration: const Duration(seconds: 2)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context); // テーマカラー切替時に即座に再描画する
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    l.courseTitle,
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  if (_saved)
                    Chip(
                      label: Text(l.savedChip),
                      backgroundColor: AppTheme.volt,
                      labelStyle: const TextStyle(
                          color: AppTheme.ink, fontWeight: FontWeight.bold),
                    ),
                  // 華為（中国本土）版だけ: いつでもプライバシーポリシーを読めるように
                  if (kHuaweiBuild)
                    TextButton.icon(
                      onPressed: () => PrivacyPolicyScreen.open(context),
                      icon: const Icon(Icons.privacy_tip_outlined, size: 18),
                      label: Text(l.privacyPolicy,
                          style: const TextStyle(fontSize: 13)),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(l.courseIntro,
                  style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 24),

              // コース名
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: l.courseName,
                  hintText: l.courseNameHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // コース全長
              TextField(
                controller: _lengthController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l.courseLength,
                  hintText: l.exampleNumber(30),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // 初回直線
              TextField(
                controller: _straightController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l.firstStraight,
                  hintText: l.exampleNumber(10),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // カーブ数
              Row(
                children: [
                  Text(l.curvesLabel, style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 16),
                  IconButton(
                    onPressed: _curveCount > 0
                        ? () => setState(() => _curveCount--)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('$_curveCount',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  IconButton(
                    onPressed: _curveCount < 10
                        ? () => setState(() => _curveCount++)
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 路面
              Text(l.surfaceLabel, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 8),
              SegmentedPills(
                compact: true,
                options: _surfaces
                    .map((s) => SegmentOption(s, Labels.surface(l, s)))
                    .toList(),
                selectedKey: _surface,
                onChanged: (s) => setState(() => _surface = s),
              ),
              const SizedBox(height: 16),

              // 天気
              Text(l.weatherLabel, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 8),
              SegmentedPills(
                compact: true,
                options: _weathers
                    .map((w) => SegmentOption(w, Labels.weather(l, w)))
                    .toList(),
                selectedKey: _weather,
                onChanged: (w) => setState(() => _weather = w),
              ),
              const SizedBox(height: 16),

              // メモ
              TextField(
                controller: _noteController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: l.memo,
                  hintText: l.memoHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              // 保存ボタン
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(l.saveCourse, style: const TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(height: 32),

              // --- 過去のコース一覧 ---
              if (_pastCourses.isNotEmpty) ...[
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  l.pastCourses,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(l.pastCoursesNote,
                    style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 12),
                ..._pastCourses.map(_buildCourseCard),
              ],
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  /// 過去コース1件分のカード表示
  Widget _buildCourseCard(Map<String, dynamic> course) {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final isToday = course['date'] == today;

    // 「30m・直線10m・カーブ2」のような要約行を組み立てる
    final details = <String>[];
    if (course['length_m'] != null) {
      details.add(l.courseLengthShort(_trimZero(course['length_m'])));
    }
    if (course['first_straight_m'] != null) {
      details.add(l.courseStraightShort(_trimZero(course['first_straight_m'])));
    }
    if ((course['curve_count'] ?? 0) > 0) {
      details.add(l.courseCurvesShort(course['curve_count'] as int));
    }
    if (course['surface'] != null) {
      details.add(Labels.surface(l, '${course['surface']}'));
    }
    if (course['weather'] != null) {
      details.add(Labels.weather(l, '${course['weather']}'));
    }

    final note = course['note'] as String?;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  course['date'] ?? '',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.grey),
                ),
                if (isToday)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Chip(
                      label: Text(l.todayChip,
                          style: const TextStyle(fontSize: 12)),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              (course['name'] as String?)?.isNotEmpty == true
                  ? course['name']
                  : l.noName,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            if (details.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(details.join(' ・ '),
                  style: const TextStyle(fontSize: 14, color: Colors.black87)),
            ],
            if (note != null && note.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(l.memoValue(note),
                  style: const TextStyle(fontSize: 13, color: Colors.grey)),
            ],
          ],
        ),
      ),
    );
  }

  /// 12.0 → "12"、12.5 → "12.5" のように余計な小数点を消す
  String _trimZero(dynamic value) {
    if (value == null) return '';
    final d = value is double ? value : double.tryParse(value.toString()) ?? 0;
    return d == d.roundToDouble() ? d.round().toString() : d.toString();
  }
}
