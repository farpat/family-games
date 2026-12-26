import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'groq_client.dart';

/// Asks Groq if a word said by a player goes with a theme.
abstract final class GroqThemeJudge {
  /// Not the model that writes the words: each model has its own quota.
  static const _model = 'openai/gpt-oss-20b';

  /// The players wait for it: later, they have already judged.
  static const _client = GroqClient(groqKey, timeout: Duration(seconds: 3));

  /// Null when Groq cannot say (no key, no network, no quota left): the
  /// players judge alone.
  static Future<bool?> judge(String theme, String word) async {
    if (groqKey.isEmpty) return null;
    try {
      final answer = await _client.ask(_body(theme, word));
      return (jsonDecode(answer) as Map<String, Object?>)['fits']! as bool;
    } catch (error) {
      debugPrint('No verdict for $word: $error');
      return null;
    }
  }

  static Map<String, Object> _body(String theme, String word) => {
    'model': _model,
    'temperature': 0,
    'reasoning_effort': 'low',
    'max_completion_tokens': 500,
    'messages': [
      {
        'role': 'system',
        'content':
            'Tu arbitres un jeu familial français. Un joueur dit un mot pour '
            'un thème. Dis si ce mot appartient au thème. Le mot vient '
            "d'une reconnaissance vocale : accepte un article, un pluriel, "
            'une faute, ou un mot du thème qui se prononce exactement pareil '
            '(« port » pour « porc »). Refuse un mot qui a seulement un '
            'rapport avec le thème.',
      },
      {'role': 'user', 'content': 'Thème : $theme. Mot : $word.'},
    ],
    'response_format': {
      'type': 'json_schema',
      'json_schema': {
        'name': 'verdict',
        'strict': true,
        'schema': {
          'type': 'object',
          'additionalProperties': false,
          'required': ['fits'],
          'properties': {
            'fits': {'type': 'boolean'},
          },
        },
      },
    },
  };
}
