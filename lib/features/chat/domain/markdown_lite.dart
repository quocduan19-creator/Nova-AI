/// Tiny Markdown splitter: fenced code blocks vs. plain text. Works on partial
/// (still streaming) text: an unterminated ``` fence is treated as an open code block.
class MdBlock {
  const MdBlock.text(this.text)
      : isCode = false,
        language = '';
  const MdBlock.code(this.text, this.language) : isCode = true;

  final bool isCode;
  final String text;
  final String language;

  @override
  bool operator ==(Object other) =>
      other is MdBlock && other.isCode == isCode && other.text == text && other.language == language;

  @override
  int get hashCode => Object.hash(isCode, text, language);

  @override
  String toString() => isCode ? 'code($language: $text)' : 'text($text)';
}

List<MdBlock> parseBlocks(String input) {
  final out = <MdBlock>[];
  final fence = RegExp(r'```([\w+#.-]*)[ \t]*\r?\n?([\s\S]*?)(```|$)');
  var pos = 0;
  for (final m in fence.allMatches(input)) {
    if (m.start > pos) {
      final t = input.substring(pos, m.start).trim();
      if (t.isNotEmpty) out.add(MdBlock.text(t));
    }
    final code = (m.group(2) ?? '').replaceAll(RegExp(r'\r?\n$'), '');
    out.add(MdBlock.code(code, (m.group(1) ?? '').trim()));
    pos = m.end;
  }
  if (pos < input.length) {
    final t = input.substring(pos).trim();
    if (t.isNotEmpty) out.add(MdBlock.text(t));
  }
  return out;
}

/// Splits `**bold**` runs: returns (text, isBold) pairs. Unclosed `**` stays literal.
List<(String, bool)> parseBold(String s) {
  final out = <(String, bool)>[];
  final re = RegExp(r'\*\*(?=\S)([\s\S]+?)(?<=\S)\*\*');
  var pos = 0;
  for (final m in re.allMatches(s)) {
    if (m.start > pos) out.add((s.substring(pos, m.start), false));
    out.add((m.group(1)!, true));
    pos = m.end;
  }
  if (pos < s.length) out.add((s.substring(pos), false));
  return out;
}
