import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Resolves token server base URL for emulator vs iOS simulator.
String defaultTokenServerBaseUrl() {
  if (Platform.isAndroid) {
    return 'http://10.0.2.2:3000';
  }
  return 'http://localhost:3000';
}

class TokenResponse {
  const TokenResponse({
    required this.token,
    required this.roomId,
    required this.userId,
  });

  final String token;
  final String roomId;
  final String userId;

  factory TokenResponse.fromJson(Map<String, dynamic> json) {
    return TokenResponse(
      token: json['token'] as String,
      roomId: json['roomId'] as String,
      userId: json['userId'] as String,
    );
  }
}

Future<TokenResponse> fetchHmsToken({
  required String userId,
  required String roomId,
  required String role,
  String? baseUrl,
}) async {
  final root = baseUrl ?? defaultTokenServerBaseUrl();
  final uri = Uri.parse('$root/token').replace(
    queryParameters: {
      'userId': userId,
      'roomId': roomId,
      'role': role,
    },
  );

  final response = await http.get(uri);
  if (response.statusCode != 200) {
    throw Exception(
      'Token request failed (${response.statusCode}): ${response.body}',
    );
  }

  return TokenResponse.fromJson(
    jsonDecode(response.body) as Map<String, dynamic>,
  );
}
