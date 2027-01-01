/// Une question du quiz. L'équivalent d'une classe Java avec des champs `final`.
class Question {
  final String id;
  final String enonce;

  /// Balise à dessiner avec la question, ou `null` s'il n'y en a pas.
  /// Le `?` signale un type qui accepte `null`.
  final String? balise;
  final List<String> choix;

  /// Position de la bonne réponse dans [choix], en partant de 0.
  final int bonneReponse;
  final String explication;
  final String source;

  const Question({
    required this.id,
    required this.enonce,
    this.balise,
    required this.choix,
    required this.bonneReponse,
    required this.explication,
    required this.source,
  });

  /// Construit une question à partir du JSON (une `Map`, comme en Java).
  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String,
      enonce: json['enonce'] as String,
      balise: json['balise'] as String?,
      choix: List<String>.from(json['choix'] as List),
      bonneReponse: json['bonneReponse'] as int,
      explication: json['explication'] as String,
      source: json['source'] as String,
    );
  }

  bool estJuste(int reponse) => reponse == bonneReponse;
}
