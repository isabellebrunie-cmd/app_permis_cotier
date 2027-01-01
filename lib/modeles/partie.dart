import 'dart:math';

import 'question.dart';

/// Une partie de quiz : les questions tirées au sort et le score.
/// Cette classe ne dépend pas de Flutter, donc elle se teste comme avec JUnit.
class Partie {
  static const int nombreDeQuestions = 10;

  final List<Question> questions;
  int _position = 0; // Le _ rend un champ privé, comme `private` en Java.
  int _score = 0;
  int? _reponse;

  Partie(List<Question> toutes, {Random? hasard})
    : questions = (List.of(
        toutes,
      )..shuffle(hasard)).take(nombreDeQuestions).toList();

  Question get question => questions[_position];
  int get numero => _position + 1;
  int get score => _score;
  int get total => questions.length;
  int? get reponse => _reponse;
  bool get aRepondu => _reponse != null;
  bool get estDerniere => numero == total;

  /// Enregistre la réponse. Seule la première compte.
  void repondre(int choix) {
    if (aRepondu) return;
    _reponse = choix;
    if (question.estJuste(choix)) _score++;
  }

  void suivante() {
    if (!aRepondu || estDerniere) return;
    _position++;
    _reponse = null;
  }
}
