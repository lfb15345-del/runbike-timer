import 'package:flutter_test/flutter_test.dart';
import 'package:runbike_app/services/interval_plan.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('いつも同じ: 合計は最後の本のあとの休みを数えない', () {
    final plan = IntervalPlan.same(20, 40, 8);
    expect(plan.count, 8);
    expect(plan.isUniform, isTrue);
    expect(plan.totalSec, 20 * 8 + 40 * 7);
  });

  test('自分のメニューの最初の中身は、1本ごとに10秒ずつ長くなる', () {
    final plan = IntervalPlan.buildUp();
    expect(plan.runs, [20, 30, 40, 50, 60, 70, 80, 90]);
    expect(plan.runOf(1), 20);
    expect(plan.runOf(8), 90);
    expect(plan.restOf(3), 40);
    expect(plan.isUniform, isFalse);
  });

  test('本数を増やすと、のび方をそのまま続ける。減らすと後ろから消える', () {
    final plan = IntervalPlan.buildUp();
    plan.setCount(10);
    expect(plan.runs.sublist(8), [100, 110]);
    expect(plan.rests.length, 10);
    plan.setCount(3);
    expect(plan.runs, [20, 30, 40]);
    plan.setCount(99);
    expect(plan.count, IntervalPlan.maxRounds);
  });

  test('1本だけ秒数を変えられる。5秒〜10分の間に収める', () {
    final plan = IntervalPlan.buildUp();
    plan.setRound(1, run: 100, rest: 0);
    expect(plan.runs[1], 100);
    expect(plan.rests[1], IntervalPlan.minSec);
    plan.setRound(0, run: 9999);
    expect(plan.runs[0], IntervalPlan.maxSec);
  });

  test('保存して読み出すと同じ中身に戻る。壊れたデータは使わない', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final plan = IntervalPlan.buildUp()..setRound(2, run: 100);
    plan.save(prefs, 'p');
    final loaded = IntervalPlan.load(prefs, 'p')!;
    expect(loaded.runs, plan.runs);
    expect(loaded.rests, plan.rests);

    await prefs.setString('bad_runs', '20,abc');
    await prefs.setString('bad_rests', '40,40');
    expect(IntervalPlan.load(prefs, 'bad'), isNull);
    expect(IntervalPlan.load(prefs, 'none'), isNull);
  });
}
