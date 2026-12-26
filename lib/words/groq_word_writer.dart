import 'dart:math';

import 'groq_client.dart';
import 'secret_word.dart';
import 'word_kind.dart';
import 'word_parser.dart';
import 'word_writer.dart';

/// Asks Groq for words.
class GroqWordWriter implements WordWriter {
  GroqWordWriter(String key)
    : _client = GroqClient(key, timeout: const Duration(seconds: 20));

  static const _model = 'openai/gpt-oss-120b';

  final GroqClient _client;
  final _random = Random();

  @override
  Future<List<SecretWord>> write(
    WordKind kind, {
    required List<String> played,
  }) async => parseWords(kind, await _client.ask(_body(kind, played)));

  Map<String, Object> _body(WordKind kind, List<String> played) {
    final themes = ([
      ...kind.themes,
    ]..shuffle(_random)).take(WordKind.themesAsked).toList();
    return {
      'model': _model,
      'temperature': kind.temperature,
      'reasoning_effort': 'medium',
      // The reasoning alone takes up to 3,000 tokens: at 4,000 the cards
      // were cut one time in two. The free plan allows 8,000 a minute.
      'max_completion_tokens': 6000,
      'messages': [
        {
          'role': 'system',
          'content':
              "Tu écris les cartes d'un jeu de société familial français, "
              'joué par des enfants dès 8 ans et leurs parents. ${kind.rule} '
              'Les mots sont en français correct, avec leurs accents, une '
              'majuscule au début, connus de tous, variés et jamais deux '
              "fois le même. Relis l'orthographe de chaque mot. Rien de "
              'violent, de sexuel ni de triste.'
              '${kind.usesForbidden ? '' : ' Laisse la liste forbidden vide.'}',
        },
        {
          'role': 'user',
          'content':
              'Écris ${kind.count} cartes, autant pour chacun de ces '
              'thèmes : ${themes.join(', ')}.'
              '${played.isEmpty ? '' : ' Mots déjà joués, à ne pas reprendre : ${played.join(', ')}.'}',
        },
      ],
      'response_format': {
        'type': 'json_schema',
        'json_schema': {
          'name': 'cards',
          'strict': true,
          'schema': _object({
            'cards': {
              'type': 'array',
              'items': _object({
                'theme': {'type': 'string', 'enum': themes},
                'word': {'type': 'string'},
                'forbidden': {
                  'type': 'array',
                  'items': {'type': 'string'},
                },
              }),
            },
          }),
        },
      },
    };
  }

  Map<String, Object> _object(Map<String, Object> properties) => {
    'type': 'object',
    'additionalProperties': false,
    'required': properties.keys.toList(),
    'properties': properties,
  };
}
