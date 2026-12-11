import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nova_ai/features/chat/data/sse_parser.dart';
import 'package:nova_ai/features/chat/domain/markdown_lite.dart';

// NOTE: not run yet (no Dart SDK in the build workspace).

void main() {
  group('SseParser', () {
    test('parses events split across chunks', () {
      final p = SseParser();
      expect(p.feed('data: {"type":"del'), isEmpty);
      final ev = p.feed('ta","text":"Hi"}\n\ndata: {"type":"done"}\n\n');
      expect(ev.map((e) => e['type']), ['delta', 'done']);
      expect(ev.first['text'], 'Hi');
    });

    test('handles CRLF and ignores malformed events', () {
      final p = SseParser();
      final ev = p.feed('data: nope\r\n\r\ndata: {"type":"start"}\r\n\r\n');
      expect(ev.single['type'], 'start');
    });

    test('keeps unicode intact', () {
      final p = SseParser();
      final ev = p.feed('data: ${jsonEncode({'type': 'delta', 'text': 'Xin chào 👋'})}\n\n');
      expect(ev.single['text'], 'Xin chào 👋');
    });
  });

  group('parseBlocks', () {
    test('plain text only', () {
      expect(parseBlocks('hello'), [const MdBlock.text('hello')]);
    });

    test('text + code + text', () {
      final b = parseBlocks('Intro\n```dart\nvoid main() {}\n```\nOutro');
      expect(b, [const MdBlock.text('Intro'), const MdBlock.code('void main() {}', 'dart'), const MdBlock.text('Outro')]);
    });

    test('unterminated fence while streaming is an open code block', () {
      final b = parseBlocks('Here:\n```py\nprint(1)');
      expect(b.last.isCode, isTrue);
      expect(b.last.text, 'print(1)');
    });
  });

  test('parseBold', () {
    expect(parseBold('a **b** c'), [('a ', false), ('b', true), (' c', false)]);
    expect(parseBold('2 ** 3'), [('2 ** 3', false)]);
  });
}
