import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../modeles/progres.dart';
import '../modeles/question.dart';
import '../modeles/theme_cours.dart';

/// Garde les progrès sur le téléphone et prévient les écrans quand ils
/// changent. `ChangeNotifier` joue le rôle d'un Observable en Java.
class Suivi extends ChangeNotifier {
  static const _cle = 'progres';

  final SharedPreferences _stockage;
  final Progres progres;

  Suivi._(this._stockage, this.progres);

  static Future<Suivi> charger() async {
    final stockage = await SharedPreferences.getInstance();
    final texte = stockage.getString(_cle);
    final progres = texte == null
        ? Progres()
        : Progres.fromJson(jsonDecode(texte) as Map<String, dynamic>);
    return Suivi._(stockage, progres);
  }

  List<Question> questionsARevoir(ThemeCours theme) => [
    for (final q in theme.questions)
      if (progres.aRevoir.contains(q.id)) q,
  ];

  void noterReponse(String idQuestion, bool juste) {
    progres.noterReponse(idQuestion, juste, DateTime.now());
    _enregistrer();
  }

  void noterQuiz(int score) {
    progres.noterQuiz(score);
    _enregistrer();
  }

  bool noterJeu(int points) {
    final record = progres.noterJeu(points, DateTime.now());
    _enregistrer();
    return record;
  }

  void _enregistrer() {
    _stockage.setString(_cle, jsonEncode(progres.toJson()));
    notifyListeners();
  }
}
