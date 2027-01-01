import 'package:material_ui/material_ui.dart';

import '../modeles/theme_cours.dart';
import '../services/suivi.dart';
import '../widgets/balise_dessin.dart';
import 'quiz_ecran.dart';

class LeconEcran extends StatefulWidget {
  final ThemeCours theme;
  final Suivi suivi;
  const LeconEcran(this.theme, this.suivi, {super.key});

  @override
  State<LeconEcran> createState() => _LeconEcranState();
}

class _LeconEcranState extends State<LeconEcran> {
  int _page = 0;

  void _suivant() {
    if (_page < widget.theme.lecon.length - 1) {
      setState(() => _page++); // setState redessine l'écran.
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => QuizEcran(widget.theme, widget.suivi),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = widget.theme.lecon;
    final page = pages[_page];
    final textes = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text('Leçon ${_page + 1}/${pages.length}')),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(value: (_page + 1) / pages.length),
            Expanded(
              child: ListView(
                key: ValueKey(_page), // revient en haut à chaque page
                padding: const EdgeInsets.all(20),
                children: [
                  Text(page.titre, style: textes.headlineSmall),
                  const SizedBox(height: 12),
                  Text(page.texte, style: textes.bodyLarge),
                  const SizedBox(height: 20),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 16,
                    runSpacing: 16,
                    children: [for (final id in page.balises) BaliseDessin(id)],
                  ),
                  if (page.astuce != null)
                    Card(
                      margin: const EdgeInsets.only(top: 20),
                      child: ListTile(
                        leading: const Icon(Icons.lightbulb_outline),
                        title: Text(page.astuce!),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  runSpacing: 8,
                  children: [
                    if (_page > 0)
                      TextButton(
                        onPressed: () => setState(() => _page--),
                        child: const Text('Précédent'),
                      ),
                    if (_page == 0) const SizedBox.shrink(),
                    FilledButton(
                      onPressed: _suivant,
                      child: Text(
                        _page < pages.length - 1 ? 'Suivant' : 'Passer au quiz',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
