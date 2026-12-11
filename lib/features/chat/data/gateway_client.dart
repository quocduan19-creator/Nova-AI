import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:nova_ai/config/app_config.dart';
import 'package:nova_ai/features/chat/domain/chat_models.dart';
import 'sse_parser.dart';

/// Failure reported by the gateway or the network. [message] is user-facing.
class GatewayFailure implements Exception {
  GatewayFailure(this.code, this.message);
  final String code;
  final String message;

  @override
  String toString() => 'GatewayFailure($code): $message';
}

String friendlyMessage(String code, [String? serverMessage]) {
  switch (code) {
    case 'network':
    case 'stream_interrupted':
    case 'upstream_unreachable':
    case 'timeout':
      return 'Connection problem. Check your network, then tap Regenerate.';
    case 'rate_limited':
    case 'upstream_rate_limited':
      return 'Too many requests right now. Please wait a moment and try again.';
    case 'blocked':
      return "NOVA can't answer this request.";
    case 'empty_response':
      return 'NOVA returned an empty answer. Tap Regenerate to try again.';
    case 'unauthenticated':
      return 'Your session expired. Please restart the app and try again.';
    case 'not_configured':
      return 'The AI Gateway address is not configured (NOVA_GATEWAY_URL). See backend/SETUP.md.';
    case 'gateway_misconfigured':
    case 'model_not_found':
      return 'The AI service is not set up correctly on the server. See backend/SETUP.md.';
    default:
      return serverMessage?.isNotEmpty == true ? serverMessage! : 'Something went wrong. Please try again.';
  }
}

/// Streams the assistant answer. The stream yields text deltas and completes
/// on `done`. Cancelling the subscription closes the connection, which makes
/// the gateway abort the Gemini request (this is what "Stop generating" does).
abstract class ChatGateway {
  Stream<String> streamChat({required List<GatewayMessage> messages, required String idToken});
}

class HttpChatGateway implements ChatGateway {
  HttpChatGateway({String? baseUrl}) : _baseUrl = baseUrl ?? AppConfig.gatewayUrl;

  final String _baseUrl;

  @override
  Stream<String> streamChat({required List<GatewayMessage> messages, required String idToken}) {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    late final StreamController<String> controller;
    StreamSubscription<String>? sub;
    var finished = false;

    void shutdown() {
      client.close(force: true);
    }

    void fail(GatewayFailure f) {
      if (finished) return;
      finished = true;
      controller.addError(f);
      controller.close();
      shutdown();
    }

    void succeed() {
      if (finished) return;
      finished = true;
      controller.close();
      shutdown();
    }

    Future<void> run() async {
      if (_baseUrl.isEmpty) {
        fail(GatewayFailure('not_configured', friendlyMessage('not_configured')));
        return;
      }
      try {
        final req = await client.postUrl(Uri.parse('$_baseUrl/v1/chat/stream'));
        req.headers.set(HttpHeaders.contentTypeHeader, 'application/json; charset=utf-8');
        req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $idToken');
        req.add(utf8.encode(jsonEncode({'messages': messages.map((m) => m.toJson()).toList()})));
        final res = await req.close();

        if (res.statusCode != 200) {
          final body = await res.transform(utf8.decoder).join();
          var code = 'http_${res.statusCode}';
          String? msg;
          try {
            final e = (jsonDecode(body) as Map<String, dynamic>)['error'] as Map<String, dynamic>;
            code = (e['code'] as String?) ?? code;
            msg = e['message'] as String?;
          } catch (_) {}
          fail(GatewayFailure(code, friendlyMessage(code, msg)));
          return;
        }

        final parser = SseParser();
        var sawDone = false;
        sub = res.transform(utf8.decoder).listen(
          (chunk) {
            for (final ev in parser.feed(chunk)) {
              final type = ev['type'];
              if (type == 'delta') {
                if (!finished) controller.add(ev['text'] as String);
              } else if (type == 'done') {
                sawDone = true;
                succeed();
              } else if (type == 'error') {
                final code = (ev['code'] as String?) ?? 'upstream_error';
                fail(GatewayFailure(code, friendlyMessage(code, ev['message'] as String?)));
              }
            }
          },
          onError: (Object _) => fail(GatewayFailure('network', friendlyMessage('network'))),
          onDone: () {
            if (!sawDone) fail(GatewayFailure('stream_interrupted', friendlyMessage('stream_interrupted')));
          },
          cancelOnError: true,
        );
      } on SocketException {
        fail(GatewayFailure('network', friendlyMessage('network')));
      } on TimeoutException {
        fail(GatewayFailure('network', friendlyMessage('network')));
      } on HttpException {
        fail(GatewayFailure('network', friendlyMessage('network')));
      } on HandshakeException {
        fail(GatewayFailure('network', friendlyMessage('network')));
      } catch (_) {
        fail(GatewayFailure('network', friendlyMessage('network')));
      }
    }

    controller = StreamController<String>(
      onListen: run,
      onCancel: () async {
        finished = true;
        await sub?.cancel();
        shutdown();
      },
    );
    return controller.stream;
  }
}
