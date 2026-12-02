// アプリ内のプライバシーポリシー（華為版）と、公開用のページの下書きが同じ文かを確かめる
// 公開用のページは git の外（ランバイク/配布用/中国向け/華為/）にあるので、無い環境では飛ばす
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:runbike_app/huawei/privacy_policy_content.dart';

const _htmlPath = '../配布用/中国向け/華為/隐私政策_下書き.html';

void main() {
  final file = File(_htmlPath);

  test('アプリ内の文が、公開用のページにも全部ある', () {
    // タグを外して、文字だけにして比べる
    final html = file
        .readAsStringSync()
        .replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '')
        .replaceAll(RegExp(r'<[^>]+>'), '');
    final texts = <String>[
      PrivacyPolicyContent.title,
      PrivacyPolicyContent.dates,
      PrivacyPolicyContent.intro,
      for (final s in PrivacyPolicyContent.sections) ...[
        s.heading,
        ...s.paragraphs,
        ...s.after,
        // 箇条書きは「相机：…」の形でページにある
        ...s.bullets,
      ],
    ];
    for (final t in texts) {
      expect(html.contains(t), isTrue, reason: '公開用のページに無い: $t');
    }
  }, skip: !file.existsSync());
}
