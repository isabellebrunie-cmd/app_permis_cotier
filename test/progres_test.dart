import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:permis_cotier/modeles/partie_jeu.dart';
import 'package:permis_cotier/modeles/progres.dart';
import 'package:permis_cotier/widgets/balise_dessin.dart';

void main() {
  final jour = DateTime(2026, 12, 30, 22);

  test('une erreur est à revoir, puis acquise une fois corrigée', () {
    final p = Progres()..noterReponse('q1', false, jour);
    expect(p.aRevoir, {'q1'});
    p.noterReponse('q1', true, jour);
    expect(p.aRevoir, isEmpty);
    expect(p.acquises, {'q1'});
  });

  test('la série compte les jours d\'affilée, même au changement d\'année', () {
    final p = Progres();
    expect(p.serie(jour), 0);
    for (final d in [
      DateTime(2026, 12, 28), // trou le 29
      DateTime(2026, 12, 30),
      DateTime(2026, 12, 31),
      DateTime(2027, 1, 1),
    ]) {
      p.noterReponse('q1', true, d);
    }
    expect(p.serie(DateTime(2027, 1, 1)), 3);
    expect(p.serie(DateTime(2027, 1, 2)), 3, reason: 'encore jouable');
    expect(p.serie(DateTime(2027, 1, 3)), 0);
  });

  test('on garde le meilleur score et le record', () {
    final p = Progres()
      ..noterQuiz(7)
      ..noterQuiz(4);
    expect(p.meilleurScore, 7);
    expect(p.noterJeu(12, jour), isTrue);
    expect(p.noterJeu(12, jour), isFalse);
    expect(p.recordJeu, 12);
  });

  test('les progrès survivent au passage en JSON', () {
    final p = Progres()
      ..noterReponse('q1', true, jour)
      ..noterReponse('q2', false, jour)
      ..noterQuiz(5)
      ..noterJeu(3, jour);
    final relu = Progres.fromJson(
      jsonDecode(jsonEncode(p.toJson())) as Map<String, dynamic>,
    );
    expect(relu.toJson(), p.toJson());
  });

  test('le jeu propose 4 choix différents et change de balise', () {
    final partie = PartieJeu(balises.keys, hasard: Random(1));
    for (var i = 0; i < 200; i++) {
      final balise = partie.balise;
      expect(partie.choix.toSet().length, 4);
      expect(partie.choix, contains(balise));
      expect(partie.repondre(balise), isTrue);
      expect(partie.repondre(balise), isFalse);
      partie.suivante();
      expect(partie.balise, isNot(balise));
    }
    expect(partie.points, 200);
  });
}
