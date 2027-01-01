import 'package:material_ui/material_ui.dart';

import '../modeles/theme_cours.dart';
import '../services/chargeur.dart';
import '../services/suivi.dart';
import '../widgets/balise_dessin.dart';
import '../widgets/carte_progres.dart';
import 'jeu_ecran.dart';
import 'lecon_ecran.dart';
import 'quiz_ecran.dart';

class AccueilEcran extends StatefulWidget {
  final Suivi suivi;
  const AccueilEcran(this.suivi, {super.key});

  @override
  State<AccueilEcran> createState() => _AccueilEcranState();
}

class _AccueilEcranState extends State<AccueilEcran> {
  // Chargé une seule fois, à la création de l'écran.
  final Future<ThemeCours> _theme = chargerTheme('balisage');

  void _ouvrir(Widget ecran) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ecran));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Permis côtier')),
      body: FutureBuilder<ThemeCours>(
        future: _theme,
        builder: (context, resultat) {
          if (resultat.hasError) {
            return Center(child: Text('Erreur : ${resultat.error}'));
          }
          if (!resultat.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final theme = resultat.data!;
          final textes = Theme.of(context).textTheme;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(theme.titre, style: textes.headlineMedium),
              const SizedBox(height: 8),
              Text(theme.resume, style: textes.bodyLarge),
              const SizedBox(height: 24),
              const Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  BaliseDessin('babord', avecNom: false, taille: 90),
                  BaliseDessin('nord', avecNom: false, taille: 90),
                  BaliseDessin('tribord', avecNom: false, taille: 90),
                ],
              ),
              const SizedBox(height: 24),
              // ListenableBuilder redessine cette partie à chaque progrès.
              ListenableBuilder(
                listenable: widget.suivi,
                builder: (context, _) => _progresEtErreurs(theme),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                icon: const Icon(Icons.menu_book),
                label: const Text('Lire la leçon'),
                onPressed: () => _ouvrir(LeconEcran(theme, widget.suivi)),
              ),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                icon: const Icon(Icons.quiz),
                label: const Text('Faire le quiz'),
                onPressed: () => _ouvrir(QuizEcran(theme, widget.suivi)),
              ),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                icon: const Icon(Icons.timer_outlined),
                label: const Text('Jouer à Balises chrono'),
                onPressed: () => _ouvrir(JeuEcran(widget.suivi)),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _progresEtErreurs(ThemeCours theme) {
    final erreurs = widget.suivi.questionsARevoir(theme).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CarteProgres(
          widget.suivi.progres,
          totalQuestions: theme.questions.length,
        ),
        if (erreurs > 0) ...[
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            icon: const Icon(Icons.healing),
            label: Text('Revoir mes erreurs ($erreurs)'),
            onPressed: () =>
                _ouvrir(QuizEcran(theme, widget.suivi, revision: true)),
          ),
        ],
      ],
    );
  }
}
