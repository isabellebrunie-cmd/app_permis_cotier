import 'dart:math';

/// Une partie du jeu : reconnaître le plus de balises possible.
/// Le chronomètre est dans l'écran ; ici, il n'y a que les règles.
class PartieJeu {
  static const int duree = 60; // secondes
  static const int nombreDeChoix = 4;

  final List<String> _balises;
  final Random _hasard;
  late String _balise;
  late List<String> _choix;
  String? _reponse;
  int _points = 0;

  PartieJeu(Iterable<String> balises, {Random? hasard})
    : _balises = balises.toList(),
      _hasard = hasard ?? Random() {
    _tirer(null);
  }

  String get balise => _balise;
  List<String> get choix => _choix;
  String? get reponse => _reponse;
  bool get aRepondu => _reponse != null;
  int get points => _points;

  /// Renvoie `true` si la réponse est juste. Seule la première compte.
  bool repondre(String id) {
    if (aRepondu) return false;
    _reponse = id;
    if (id != _balise) return false;
    _points++;
    return true;
  }

  void suivante() => _tirer(_balise);

  /// Tire une balise différente de [precedente] et trois mauvaises réponses.
  void _tirer(String? precedente) {
    final possibles = _balises.where((b) => b != precedente).toList();
    _balise = possibles[_hasard.nextInt(possibles.length)];
    final autres = _balises.where((b) => b != _balise).toList()
      ..shuffle(_hasard);
    _choix = [_balise, ...autres.take(nombreDeChoix - 1)]..shuffle(_hasard);
    _reponse = null;
  }
}
