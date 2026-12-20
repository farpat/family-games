import 'package:family_games/games/riddle/answer_match.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const heardRight = {
    'without the article': ('La tour Eiffel', 'tour Eiffel'),
    'inside a sentence': ('Le parapluie', 'je pense que c\'est un parapluie'),
    'in the plural': ('Le pingouin', 'des pingouins'),
    'without accents': ('Le réveil', 'reveil'),
    'with œ written oe': ('L\'œuf', 'un oeuf'),
    'with a hyphen or not': ('L\'arc-en-ciel', 'arc en ciel'),
    'with one letter wrong': ('Le caméléon', 'le cameleo'),
    'by its proper noun alone': ('Le château de Versailles', 'Versailles'),
    'by a proper noun after one noun': ('La tour Eiffel', 'Eiffel'),
  };
  for (final MapEntry(key: name, value: (answer, heard))
      in heardRight.entries) {
    test('hears the answer $name', () {
      expect(saysAnswer(answer, [heard]), isTrue);
    });
  }

  const heardWrong = {
    'another word': ('La lune', 'le soleil'),
    'a word one letter away': ('La lune', 'la dune'),
    'only part of the answer': ('La pomme de terre', 'une pomme'),
    'nothing': ('Le livre', ''),
    'half of a full name': ('Marie Curie', 'Curie'),
  };
  for (final MapEntry(key: name, value: (answer, heard))
      in heardWrong.entries) {
    test('refuses $name', () {
      expect(saysAnswer(answer, [heard]), isFalse);
    });
  }

  test('any guess of the phone can be the answer', () {
    expect(saysAnswer('Le savon', ['ça va on', 'le savon']), isTrue);
  });
}
