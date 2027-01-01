import 'package:material_ui/material_ui.dart';

import '../modeles/theme_cours.dart';
import '../services/suivi.dart';
import 'quiz_ecran.dart';

class ResultatEcran extends StatelessWidget {
  final ThemeCours theme;
  final Suivi suivi;
  final int score;
  final int total;

  const ResultatEcran({
    super.key,
    required this.theme,
    required this.suivi,
    required this.score,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final textes = Theme.of(context).textTheme;
    final erreurs = suivi.questionsARevoir(theme).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Résultat')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('$score/$total', style: textes.displayLarge),
              const SizedBox(height: 12),
              // Exercice 1 du README : un message différent selon le score.
              const Text('Quiz terminé'),
              const SizedBox(height: 32),
              FilledButton.icon(
                icon: const Icon(Icons.replay),
                label: const Text('Recommencer'),
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => QuizEcran(theme, suivi)),
                ),
              ),
              if (erreurs > 0) ...[
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.healing),
                  label: Text('Revoir mes erreurs ($erreurs)'),
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => QuizEcran(theme, suivi, revision: true),
                    ),
                  ),
                ),
              ],
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text("Retour à l'accueil"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
