/// Build-time configuration. Nothing here is a secret: the Gemini API key lives
/// only on the backend. Pass the gateway URL when building:
///
///   flutter run --dart-define=NOVA_GATEWAY_URL=https://nova-gateway-xxxx.a.run.app
abstract final class AppConfig {
  static const gatewayUrl = String.fromEnvironment('NOVA_GATEWAY_URL');
}
