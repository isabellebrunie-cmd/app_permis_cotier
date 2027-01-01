/// Ce que l'application retient d'une utilisation à l'autre.
/// Comme [Partie], cette classe ne dépend pas de Flutter.
class Progres {
  /// Questions dont la dernière réponse était juste.
  final Set<String> acquises;

  /// Questions dont la dernière réponse était fausse.
  final Set<String> aRevoir;

  /// Jours de révision, au format `2026-12-30`.
  final Set<String> jours;
  int? meilleurScore;
  int recordJeu;

  Progres({
    Set<String>? acquises,
    Set<String>? aRevoir,
    Set<String>? jours,
    this.meilleurScore,
    this.recordJeu = 0,
  }) : acquises = acquises ?? {},
       aRevoir = aRevoir ?? {},
       jours = jours ?? {};

  factory Progres.fromJson(Map<String, dynamic> json) {
    Set<String> lire(String cle) =>
        Set<String>.from(json[cle] as List? ?? const []);
    return Progres(
      acquises: lire('acquises'),
      aRevoir: lire('aRevoir'),
      jours: lire('jours'),
      meilleurScore: json['meilleurScore'] as int?,
      recordJeu: json['recordJeu'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'acquises': acquises.toList(),
    'aRevoir': aRevoir.toList(),
    'jours': jours.toList(),
    'meilleurScore': meilleurScore,
    'recordJeu': recordJeu,
  };

  void noterReponse(String idQuestion, bool juste, DateTime date) {
    (juste ? acquises : aRevoir).add(idQuestion);
    (juste ? aRevoir : acquises).remove(idQuestion);
    jours.add(_cle(date));
  }

  void noterQuiz(int score) {
    if (score > (meilleurScore ?? -1)) meilleurScore = score;
  }

  /// Renvoie `true` si le record est battu.
  bool noterJeu(int points, DateTime date) {
    jours.add(_cle(date));
    if (points <= recordJeu) return false;
    recordJeu = points;
    return true;
  }

  /// Nombre de jours de révision d'affilée. La série tient encore si le
  /// dernier jour était hier : il reste la journée pour la prolonger.
  int serie(DateTime aujourdhui) {
    var jour = aujourdhui;
    if (!jours.contains(_cle(jour))) jour = _veille(jour);
    var total = 0;
    while (jours.contains(_cle(jour))) {
      total++;
      jour = _veille(jour);
    }
    return total;
  }

  static DateTime _veille(DateTime d) => DateTime(d.year, d.month, d.day - 1);

  static String _cle(DateTime d) =>
      '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';
}
