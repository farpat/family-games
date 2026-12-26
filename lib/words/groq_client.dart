import 'dart:convert';
import 'dart:io';

/// Empty when the app was built without a key: the games do without the AI.
const groqKey = String.fromEnvironment('GROQ_API_KEY');

/// Sends one question to Groq. The free plan gives, for each model, 100
/// requests a day and 10 a minute.
class GroqClient {
  const GroqClient(this._key, {required this.timeout});

  final String _key;
  final Duration timeout;

  /// The text of the answer. Throws when there is none in time.
  Future<String> ask(Map<String, Object> body) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      return await _send(client, body).timeout(timeout);
    } finally {
      client.close(force: true);
    }
  }

  Future<String> _send(HttpClient client, Map<String, Object> body) async {
    final request = await client.postUrl(
      Uri.https('api.groq.com', '/openai/v1/chat/completions'),
    );
    request.headers
      ..set(HttpHeaders.authorizationHeader, 'Bearer $_key')
      ..contentType = ContentType.json;
    request.add(utf8.encode(jsonEncode(body)));
    final response = await request.close();
    final text = await utf8.decodeStream(response);
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('Groq ${response.statusCode}: $text');
    }
    final answer = jsonDecode(text) as Map<String, Object?>;
    final choice = (answer['choices']! as List).first as Map<String, Object?>;
    final message = choice['message']! as Map<String, Object?>;
    return message['content']! as String;
  }
}
