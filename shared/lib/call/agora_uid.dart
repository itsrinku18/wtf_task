/// Stable Agora UID from app user id (must match token_server/server.js).
int agoraUidFromUserId(String userId) {
  var hash = 0;
  for (final unit in userId.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  final uid = hash % 2147483647;
  return uid == 0 ? 1 : uid;
}
