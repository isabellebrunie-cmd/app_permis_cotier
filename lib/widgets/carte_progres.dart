import 'package:material_ui/material_ui.dart';

import '../modeles/progres.dart';

/// Résumé des progrès affiché sur l'accueil.
class CarteProgres extends StatelessWidget {
  final Progres progres;
  final int totalQuestions;

  const CarteProgres(this.progres, {super.key, required this.totalQuestions});

  @override
  Widget build(BuildContext context) {
    final acquises = progres.acquises.length;
    final serie = progres.serie(DateTime.now());
    final meilleur = progres.meilleurScore;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Questions acquises : $acquises sur $totalQuestions',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: (acquises / totalQuestions).clamp(0, 1).toDouble(),
              minHeight: 8,
            ),
            const SizedBox(height: 12),
            Text('Jours de révision d\'affilée : $serie'),
            Text(
              'Meilleur score au quiz : '
              '${meilleur == null ? 'aucun quiz terminé' : '$meilleur/10'}',
            ),
            Text('Record au jeu : ${progres.recordJeu}'),
          ],
        ),
      ),
    );
  }
}
