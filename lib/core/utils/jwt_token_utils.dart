import 'dart:convert';

bool isJwtExpired(String? token, {DateTime? now}) {
  if (token == null || token.trim().isEmpty) return true;

  final normalizedToken = token.trim().replaceFirst(
    RegExp(r'^Bearer\s+', caseSensitive: false),
    '',
  );
  final segments = normalizedToken.split('.');
  if (segments.length != 3) return true;

  try {
    final payload = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(segments[1]))),
    );
    if (payload is! Map<String, dynamic> || payload['exp'] is! num) {
      return true;
    }

    final expirationMilliseconds = (payload['exp'] as num) * 1000;
    return (now ?? DateTime.now()).millisecondsSinceEpoch >=
        expirationMilliseconds;
  } on FormatException {
    return true;
  }
}
