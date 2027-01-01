import 'lecon.dart';
import 'question.dart';

/// Un thème du programme : sa leçon et ses questions.
/// Le nom `Theme` est déjà pris par Flutter, d'où `ThemeCours`.
class ThemeCours {
  final String titre;
  final String resume;
  final List<PageLecon> lecon;
  final List<Question> questions;

  const ThemeCours({
    required this.titre,
    required this.resume,
    required this.lecon,
    required this.questions,
  });

  factory ThemeCours.fromJson(Map<String, dynamic> json) {
    return ThemeCours(
      titre: json['titre'] as String,
      resume: json['resume'] as String,
      lecon: [
        for (final page in json['lecon'] as List)
          PageLecon.fromJson(page as Map<String, dynamic>),
      ],
      questions: [
        for (final question in json['questions'] as List)
          Question.fromJson(question as Map<String, dynamic>),
      ],
    );
  }
}
