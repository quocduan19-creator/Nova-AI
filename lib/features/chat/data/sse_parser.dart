import 'dart:convert';

/// Incremental Server-Sent-Events parser for the gateway stream
/// (`data: {json}\n\n`). Safe against events split across network chunks.
class SseParser {
  String _buf = '';

  List<Map<String, dynamic>> feed(String chunk) {
    _buf += chunk.replaceAll('\r\n', '\n');
    final out = <Map<String, dynamic>>[];
    int i;
    while ((i = _buf.indexOf('\n\n')) >= 0) {
      final block = _buf.substring(0, i);
      _buf = _buf.substring(i + 2);
      for (final line in block.split('\n')) {
        if (!line.startsWith('data:')) continue;
        try {
          final j = jsonDecode(line.substring(5).trim());
          if (j is Map<String, dynamic>) out.add(j);
        } catch (_) {
          // ignore malformed event
        }
      }
    }
    return out;
  }
}
