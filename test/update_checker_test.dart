import 'package:flutter_test/flutter_test.dart';
import 'package:runbike_app/services/update_checker.dart';

void main() {
  test('ふつうのビルド（iPhone・Google Play・Web）では新しい版のお知らせを使わない', () {
    expect(UpdateChecker.isEnabled, isFalse);
  });

  test('置いてある版のほうが新しいときだけ知らせる', () {
    expect(UpdateChecker.isNewer(34, 33), isTrue);
    expect(UpdateChecker.isNewer(33, 33), isFalse);
    expect(UpdateChecker.isNewer(32, 33), isFalse);
    // いまの版の番号が読めなかったときは知らせない
    expect(UpdateChecker.isNewer(34, 0), isFalse);
  });

  test('置いてある版の番号を読む', () {
    final latest = UpdateChecker.parse(
        '{"version":"1.2.9","build":33,"url":"https://runbike.hrv-research.com/"}');
    expect(latest, isNotNull);
    expect(latest!.version, '1.2.9');
    expect(latest.build, 33);
    expect(latest.url, 'https://runbike.hrv-research.com/');
  });

  test('形がおかしいとき・https でないときは使わない', () {
    expect(UpdateChecker.parse('[]'), isNull);
    expect(UpdateChecker.parse('{"version":"1.2.9","build":"33","url":"https://a/"}'),
        isNull);
    expect(UpdateChecker.parse('{"version":"1.2.9","build":33,"url":"http://a/"}'),
        isNull);
  });
}
