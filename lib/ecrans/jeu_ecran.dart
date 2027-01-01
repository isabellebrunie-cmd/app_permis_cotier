import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../modeles/partie_jeu.dart';
import '../services/suivi.dart';
import '../widgets/balise_dessin.dart';

class JeuEcran extends StatefulWidget {
  final Suivi suivi;
  const JeuEcran(this.suivi, {super.key});

  @override
  State<JeuEcran> createState() => _JeuEcranState();
}

class _JeuEcranState extends State<JeuEcran> {
  PartieJeu? _partie; // null tant que la partie n'a pas commencé
  Timer? _chrono;
  Timer? _pause;
  int _secondes = 0;
  bool _record = false;

  void _demarrer() {
    setState(() {
      _partie = PartieJeu(balises.keys);
      _secondes = PartieJeu.duree;
      _record = false;
    });
    _chrono = Timer.periodic(const Duration(seconds: 1), (_) => _tic());
  }

  void _tic() {
    setState(() => _secondes--);
    if (_secondes > 0) return;
    _chrono?.cancel();
    _pause?.cancel();
    final record = widget.suivi.noterJeu(_partie!.points);
    setState(() => _record = record);
  }

  void _repondre(String id) {
    final juste = _partie!.repondre(id);
    setState(() {});
    // Après une erreur, on laisse le temps de lire la bonne réponse.
    _pause = Timer(Duration(milliseconds: juste ? 350 : 1500), () {
      setState(_partie!.suivante);
    });
  }

  @override
  void dispose() {
    // Sans cela, les minuteurs continueraient après la fermeture de l'écran.
    _chrono?.cancel();
    _pause?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final partie = _partie;
    return Scaffold(
      appBar: AppBar(title: const Text('Balises chrono')),
      body: SafeArea(
        child: partie == null
            ? _accueil()
            : _secondes > 0
            ? _jeu(partie)
            : _fin(partie),
      ),
    );
  }

  Widget _accueil() {
    return _centre([
      const Icon(Icons.timer_outlined, size: 72),
      const SizedBox(height: 16),
      Text(
        'Reconnaissez le plus de balises possible en '
        '${PartieJeu.duree} secondes. Une erreur ne retire pas de point, '
        'mais elle fait perdre du temps.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
      const SizedBox(height: 24),
      FilledButton(onPressed: _demarrer, child: const Text('Commencer')),
    ]);
  }

  Widget _jeu(PartieJeu partie) {
    final textes = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text('$_secondes s', style: textes.headlineSmall),
            Text('Points : ${partie.points}', style: textes.headlineSmall),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: _secondes / PartieJeu.duree),
        const SizedBox(height: 20),
        Center(child: BaliseDessin(partie.balise, avecNom: false, taille: 150)),
        const SizedBox(height: 16),
        for (final id in partie.choix) _choix(partie, id),
      ],
    );
  }

  Widget _choix(PartieJeu partie, String id) {
    Color? fond;
    IconData? icone;
    if (partie.aRepondu && id == partie.balise) {
      fond = const Color(0xFFC8E6C9);
      icone = Icons.check_circle;
    } else if (id == partie.reponse) {
      fond = const Color(0xFFFFCDD2);
      icone = Icons.cancel;
    }
    return Card(
      color: fond,
      child: ListTile(
        title: Text(balises[id]!.nom),
        trailing: icone == null ? null : Icon(icone),
        onTap: partie.aRepondu ? null : () => _repondre(id),
      ),
    );
  }

  Widget _fin(PartieJeu partie) {
    final textes = Theme.of(context).textTheme;
    final n = partie.points;
    return _centre([
      Text('$n', style: textes.displayLarge),
      Text(n > 1 ? 'balises reconnues' : 'balise reconnue'),
      const SizedBox(height: 12),
      Text(
        _record
            ? 'Nouveau record !'
            : 'Votre record : ${widget.suivi.progres.recordJeu}',
        style: textes.titleMedium,
      ),
      const SizedBox(height: 32),
      FilledButton.icon(
        icon: const Icon(Icons.replay),
        label: const Text('Rejouer'),
        onPressed: _demarrer,
      ),
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text("Retour à l'accueil"),
      ),
    ]);
  }

  Widget _centre(List<Widget> enfants) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: enfants),
      ),
    );
  }
}
