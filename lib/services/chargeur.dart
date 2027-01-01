import 'dart:convert';

import 'package:flutter/services.dart';

import '../modeles/theme_cours.dart';

/// Lit un thème dans `assets/themes/`. `Future` et `await` servent à attendre
/// la lecture du fichier sans bloquer l'écran.
Future<ThemeCours> chargerTheme(String nom) async {
  final texte = await rootBundle.loadString('assets/themes/$nom.json');
  return ThemeCours.fromJson(jsonDecode(texte) as Map<String, dynamic>);
}
