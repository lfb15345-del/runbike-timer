import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:runbike_app/services/voice_countdown.dart';

void main() {
  test('60秒までは1秒ごと、120秒までは10秒ごとに読む', () {
    expect(VoiceCountdown.shouldSay(0), isFalse);
    expect(VoiceCountdown.shouldSay(1), isTrue);
    expect(VoiceCountdown.shouldSay(59), isTrue);
    expect(VoiceCountdown.shouldSay(60), isTrue);
    expect(VoiceCountdown.shouldSay(61), isFalse);
    expect(VoiceCountdown.shouldSay(70), isTrue);
    expect(VoiceCountdown.shouldSay(115), isFalse);
    expect(VoiceCountdown.shouldSay(120), isTrue);
    expect(VoiceCountdown.shouldSay(130), isFalse);
  });

  test('読む数字の音のファイルが、どの言語にもそろっている', () {
    for (final lang in VoiceCountdown.languages) {
      for (var s = 1; s <= 600; s++) {
        if (!VoiceCountdown.shouldSay(s)) continue;
        final file = File('assets/voice/$lang/$s.mp3');
        expect(file.existsSync(), isTrue, reason: '${file.path} がない');
      }
    }
  });

  test('選ぶ窓に出す言語名がそろっている', () {
    for (final lang in VoiceCountdown.languages) {
      expect(VoiceCountdown.languageNames[lang], isNotNull);
    }
  });
}
