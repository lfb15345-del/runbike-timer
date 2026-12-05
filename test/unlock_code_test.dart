// 中国直接配布APK向け: オフライン解除コードの生成・検証と通常ビルドへの非影響を確かめるテスト
import 'package:flutter_test/flutter_test.dart';
import 'package:runbike_app/china_direct/trial_manager.dart';
import 'package:runbike_app/china_direct/unlock_code.dart';

void main() {
  const testSecret = 'runbike-test-secret-key-2026';

  group('オフライン解除コード（UnlockCode）', () {
    test('種文字列から生成したコードが Python / Cloudflare Worker と完全一致し検証に通る', () {
      final code = UnlockCode.generateFromSeed(testSecret, 'cs_test_abc123');
      expect(code, 'RB-R32K-EUR6-A53U');
      expect(UnlockCode.verify(code, testSecret), isTrue);
    });

    test('小文字・ハイフンなし・空白あり・RB省略でも正しく検証できる', () {
      final code = UnlockCode.generateFromSeed(testSecret, 'cs_live_order99');
      expect(UnlockCode.verify(code.toLowerCase(), testSecret), isTrue);
      expect(UnlockCode.verify(code.replaceAll('-', ''), testSecret), isTrue);
      expect(UnlockCode.verify('  ${code.replaceAll('-', ' ')}  ', testSecret), isTrue);
      expect(UnlockCode.verify(code.substring(3), testSecret), isTrue);
    });

    test('1文字でも改ざんされたコードや別シークレットは拒否する', () {
      final code = UnlockCode.generateFromSeed(testSecret, 'cs_live_order99');
      final lastChar = code[code.length - 1];
      final altChar = lastChar == 'A' ? 'B' : 'A';
      final tampered = '${code.substring(0, code.length - 1)}$altChar';

      expect(UnlockCode.verify(tampered, testSecret), isFalse);
      expect(UnlockCode.verify(code, 'wrong-secret'), isFalse);
      expect(UnlockCode.verify(code, ''), isFalse);
      expect(UnlockCode.verify('RB-0000-0000-0000', testSecret), isFalse);
      expect(UnlockCode.verify('invalid', testSecret), isFalse);
    });
  });

  group('通常ビルド（iOS / Google Play / Web）への非影響', () {
    test('STORE未指定の通常ビルドでは体験制限が無効になっている', () {
      expect(TrialManager.isActive, isFalse);
      expect(TrialManager.isUnlocked, isTrue);
      expect(TrialManager.canStartRun, isTrue);
    });
  });
}
