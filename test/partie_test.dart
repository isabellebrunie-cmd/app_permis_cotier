import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:permis_cotier/modeles/partie.dart';
import 'package:permis_cotier/modeles/theme_cours.dart';
import 'package:permis_cotier/widgets/balise_dessin.dart';

void main() {
  final theme = ThemeCours.fromJson(
    jsonDecode(File('assets/themes/balisage.json').readAsStringSync())
        as Map<String, dynamic>,
  );

  test('une partie tire 10 questions différentes', () {
    final partie = Partie(theme.questions);
    expect(partie.total, 10);
    expect(partie.questions.map((q) => q.id).toSet().length, 10);
  });

  test('tout juste donne 10/10', () {
    final partie = Partie(theme.questions);
    for (var i = 0; i < 10; i++) {
      partie.repondre(partie.question.bonneReponse);
      partie.suivante();
    }
    expect(partie.score, 10);
  });

  test('une erreur ne rapporte rien et seule la première réponse compte', () {
    final partie = Partie(theme.questions);
    final bonne = partie.question.bonneReponse;
    partie.repondre(bonne == 0 ? 1 : 0);
    partie.repondre(bonne);
    expect(partie.score, 0);
  });

  test('on ne passe pas à la suite sans répondre', () {
    final partie = Partie(theme.questions)..suivante();
    expect(partie.numero, 1);
  });

  test('les 20 questions et la leçon sont complètes', () {
    expect(theme.questions.length, 20);
    for (final q in theme.questions) {
      expect(q.choix.toSet().length, q.choix.length, reason: q.id);
      expect(q.bonneReponse, inInclusiveRange(0, q.choix.length - 1));
      expect(q.explication, isNotEmpty);
      expect(q.source, isNotEmpty);
      if (q.balise != null) expect(balises, contains(q.balise));
    }
    for (final page in theme.lecon) {
      for (final id in page.balises) {
        expect(balises, contains(id));
      }
    }
  });
}
