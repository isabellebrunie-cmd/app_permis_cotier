import 'package:material_ui/material_ui.dart';

import '../modeles/partie.dart';
import '../modeles/theme_cours.dart';
import '../services/suivi.dart';
import '../widgets/balise_dessin.dart';
import 'resultat_ecran.dart';

class QuizEcran extends StatefulWidget {
  final ThemeCours theme;
  final Suivi suivi;

  /// Vrai pour rejouer seulement les questions ratées.
  final bool revision;

  const QuizEcran(this.theme, this.suivi, {super.key, this.revision = false});

  @override
  State<QuizEcran> createState() => _QuizEcranState();
}

class _QuizEcranState extends State<QuizEcran> {
  late final Partie _partie = Partie(
    widget.revision
        ? widget.suivi.questionsARevoir(widget.theme)
        : widget.theme.questions,
  );

  void _repondre(int choix) {
    setState(() => _partie.repondre(choix));
    final question = _partie.question;
    widget.suivi.noterReponse(question.id, question.estJuste(choix));
  }

  void _continuer() {
    if (_partie.estDerniere) {
      // Le meilleur score ne compte que les quiz complets.
      if (!widget.revision) widget.suivi.noterQuiz(_partie.score);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ResultatEcran(
            theme: widget.theme,
            suivi: widget.suivi,
            score: _partie.score,
            total: _partie.total,
          ),
        ),
      );
    } else {
      setState(_partie.suivante);
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = _partie.question;
    final textes = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('Question ${_partie.numero}/${_partie.total}'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(value: _partie.numero / _partie.total),
            Expanded(
              child: ListView(
                key: ValueKey(_partie.numero),
                padding: const EdgeInsets.all(20),
                children: [
                  Text(question.enonce, style: textes.titleLarge),
                  const SizedBox(height: 16),
                  if (question.balise != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Center(
                        child: BaliseDessin(question.balise!, avecNom: false),
                      ),
                    ),
                  for (var i = 0; i < question.choix.length; i++) _choix(i),
                  if (_partie.aRepondu) _correction(),
                ],
              ),
            ),
            if (_partie.aRepondu)
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _continuer,
                    child: Text(
                      _partie.estDerniere
                          ? 'Voir mon score'
                          : 'Question suivante',
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _choix(int i) {
    final question = _partie.question;
    Color? fond;
    IconData? icone;
    if (_partie.aRepondu) {
      if (question.estJuste(i)) {
        fond = const Color(0xFFC8E6C9);
        icone = Icons.check_circle;
      } else if (i == _partie.reponse) {
        fond = const Color(0xFFFFCDD2);
        icone = Icons.cancel;
      }
    }
    return Card(
      color: fond,
      child: ListTile(
        title: Text(question.choix[i]),
        trailing: icone == null ? null : Icon(icone),
        onTap: _partie.aRepondu ? null : () => _repondre(i),
      ),
    );
  }

  Widget _correction() {
    final question = _partie.question;
    final textes = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question.estJuste(_partie.reponse!) ? 'Bonne réponse' : 'Raté',
            style: textes.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(question.explication, style: textes.bodyLarge),
          const SizedBox(height: 8),
          Text('Source : ${question.source}', style: textes.bodySmall),
        ],
      ),
    );
  }
}
