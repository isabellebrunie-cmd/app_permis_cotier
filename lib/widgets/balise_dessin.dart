import 'package:material_ui/material_ui.dart';

enum Forme { cylindre, cone, sphere, espar }

/// Description d'une balise : le dessin en est déduit.
class Balise {
  final String nom;
  final Forme forme;
  final List<Color> bandes; // de haut en bas, ou de gauche à droite
  final bool verticales;
  final String voyant;

  const Balise(
    this.nom,
    this.forme,
    this.bandes,
    this.voyant, {
    this.verticales = false,
  });
}

const _rouge = Color(0xFFD32F2F);
const _vert = Color(0xFF2E7D32);
const _jaune = Color(0xFFFFC400);
const _noir = Color(0xFF1B1B1B);
const _blanc = Color(0xFFFFFFFF);

const Map<String, Balise> balises = {
  'babord': Balise('Latérale bâbord', Forme.cylindre, [_rouge], 'cylindre'),
  'tribord': Balise('Latérale tribord', Forme.cone, [_vert], 'cone'),
  'nord': Balise('Cardinale nord', Forme.espar, [_noir, _jaune], 'haut haut'),
  'est': Balise('Cardinale est', Forme.espar, [
    _noir,
    _jaune,
    _noir,
  ], 'haut bas'),
  'sud': Balise('Cardinale sud', Forme.espar, [_jaune, _noir], 'bas bas'),
  'ouest': Balise('Cardinale ouest', Forme.espar, [
    _jaune,
    _noir,
    _jaune,
  ], 'bas haut'),
  'danger_isole': Balise('Danger isolé', Forme.espar, [
    _noir,
    _rouge,
    _noir,
    _rouge,
    _noir,
  ], 'boules'),
  'eaux_saines': Balise(
    'Eaux saines',
    Forme.sphere,
    [_rouge, _blanc, _rouge, _blanc, _rouge],
    'boule',
    verticales: true,
  ),
  'speciale': Balise('Marque spéciale', Forme.espar, [_jaune], 'croix'),
  'plage_babord': Balise('Chenal de plage, bâbord', Forme.cylindre, [
    _jaune,
  ], ''),
  'plage_tribord': Balise('Chenal de plage, tribord', Forme.cone, [_jaune], ''),
  'plage_limite': Balise('Limite de zone', Forme.sphere, [_jaune], ''),
};

/// Dessine une balise. [avecNom] est faux dans le quiz, pour ne rien dévoiler.
class BaliseDessin extends StatelessWidget {
  final String id;
  final bool avecNom;
  final double taille;

  const BaliseDessin(
    this.id, {
    super.key,
    this.avecNom = true,
    this.taille = 130,
  });

  @override
  Widget build(BuildContext context) {
    final balise = balises[id]!;
    return Semantics(
      label: avecNom ? balise.nom : 'Dessin de la balise à identifier',
      excludeSemantics: true,
      child: SizedBox(
        width: taille,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomPaint(
              size: Size(taille, taille * 1.35),
              painter: _BalisePainter(balise),
            ),
            if (avecNom)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(balise.nom, textAlign: TextAlign.center),
              ),
          ],
        ),
      ),
    );
  }
}

class _BalisePainter extends CustomPainter {
  final Balise b;
  _BalisePainter(this.b);

  @override
  void paint(Canvas canvas, Size size) {
    // On dessine dans un repère de 100 x 135, agrandi à la taille voulue.
    canvas.scale(size.width / 100);
    canvas.clipRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 100, 135),
        const Radius.circular(10),
      ),
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 100, 135),
      Paint()..color = const Color(0xFFDDEFF7),
    );

    // Support du voyant.
    if (b.voyant.isNotEmpty) {
      canvas.drawRect(
        const Rect.fromLTWH(49, 8, 2, 50),
        Paint()..color = _noir,
      );
    }

    final corps = Path();
    switch (b.forme) {
      case Forme.cylindre:
        corps.addRect(const Rect.fromLTRB(29, 60, 71, 120));
      case Forme.cone:
        corps.addPolygon(const [
          Offset(50, 52),
          Offset(76, 120),
          Offset(24, 120),
        ], true);
      case Forme.sphere:
        corps.addOval(const Rect.fromLTRB(20, 56, 80, 116));
      case Forme.espar:
        corps.addRect(const Rect.fromLTRB(40, 48, 60, 120));
    }
    final cadre = corps.getBounds();
    canvas.save();
    canvas.clipPath(corps);
    final n = b.bandes.length;
    for (var i = 0; i < n; i++) {
      final bande = b.verticales
          ? Rect.fromLTWH(
              cadre.left + cadre.width * i / n,
              cadre.top,
              cadre.width / n,
              cadre.height,
            )
          : Rect.fromLTWH(
              cadre.left,
              cadre.top + cadre.height * i / n,
              cadre.width,
              cadre.height / n,
            );
      canvas.drawRect(bande, Paint()..color = b.bandes[i]);
    }
    canvas.restore();
    canvas.drawPath(corps, _trait());
    _voyant(canvas);

    // La mer passe devant le bas de la balise.
    canvas.drawRect(
      const Rect.fromLTWH(0, 110, 100, 25),
      Paint()..color = const Color(0xFF3A8FB7),
    );
  }

  Paint _trait() => Paint()
    ..color = _noir
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1;

  void _forme(Canvas c, Path p, Color couleur) {
    c.drawPath(p, Paint()..color = couleur);
    c.drawPath(p, _trait());
  }

  Path _cone(double haut, bool pointeEnHaut, [double hauteur = 16]) =>
      Path()..addPolygon(
        pointeEnHaut
            ? [
                Offset(50, haut),
                Offset(60, haut + hauteur),
                Offset(40, haut + hauteur),
              ]
            : [Offset(40, haut), Offset(60, haut), Offset(50, haut + hauteur)],
        true,
      );

  Path _boule(double y) =>
      Path()..addOval(Rect.fromCircle(center: Offset(50, y), radius: 8));

  void _voyant(Canvas c) {
    switch (b.voyant) {
      case 'cylindre':
        _forme(c, Path()..addRect(const Rect.fromLTRB(41, 22, 59, 42)), _rouge);
      case 'cone':
        _forme(c, _cone(18, true, 20), _vert);
      case 'boule':
        _forme(c, _boule(32), _rouge);
      case 'boules':
        _forme(c, _boule(16), _noir);
        _forme(c, _boule(35), _noir);
      case 'croix':
        final p = Paint()
          ..color = _jaune
          ..strokeWidth = 5;
        final bord = Paint()
          ..color = _noir
          ..strokeWidth = 7;
        for (final pinceau in [bord, p]) {
          c.drawLine(const Offset(41, 20), const Offset(59, 38), pinceau);
          c.drawLine(const Offset(59, 20), const Offset(41, 38), pinceau);
        }
      case '':
        break;
      default:
        final sens = b.voyant.split(' ');
        _forme(c, _cone(8, sens[0] == 'haut'), _noir);
        _forme(c, _cone(27, sens[1] == 'haut'), _noir);
    }
  }

  @override
  bool shouldRepaint(_BalisePainter ancien) => ancien.b != b;
}
