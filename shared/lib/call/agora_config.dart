/// Public Agora App ID (safe in client; override via --dart-define=AGORA_APP_ID=...).
abstract final class AgoraConfig {
  static const String appId = String.fromEnvironment(
    'AGORA_APP_ID',
    defaultValue: '',
  );
}
