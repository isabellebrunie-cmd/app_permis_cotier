# Permis côtier

Application Flutter pour apprendre le code du permis côtier. Thème disponible : le balisage, avec une leçon, un quiz, la révision des erreurs et un jeu chronométré.

## Lancer l'application

Dans un terminal ouvert dans ce dossier :

```
flutter pub get
flutter test
flutter run
```

Avant `flutter run`, branchez le téléphone en USB et activez le débogage USB (options pour les développeurs).
Si le dossier `android` manque, créez-le avec `flutter create --platforms=android --org fr.permiscotier .`
Le fichier `test/widget_test.dart` ajouté par cette commande est un exemple qui échoue ici : supprimez-le.

## Où trouver quoi

| Dossier | Rôle | Équivalent Java |
| --- | --- | --- |
| `lib/modeles` | Question, leçon, thème, parties en cours, progrès | Classes métier |
| `lib/services` | Lecture du JSON, enregistrement des progrès | Couche d'accès aux données |
| `lib/ecrans` | Accueil, leçon, quiz, résultat, jeu | Vues JavaFX et contrôleurs |
| `lib/widgets` | Dessin des balises, carte des progrès | Composants réutilisables |
| `assets/themes` | Cours et questions en JSON | Fichier de ressources |
| `test` | Tests automatiques | Tests JUnit |

## À vous de coder

1. **Un message selon le score** (`lib/ecrans/resultat_ecran.dart`). Remplacez « Quiz terminé » par trois messages différents : 9 ou 10, de 6 à 8, moins de 6. Piste : une méthode `String get message` avec des `if`, puis `Text(message)` sans `const`. Une révision des erreurs peut compter moins de 10 questions : comparez plutôt `score / total` à 0.9 et 0.6.
2. **Une 21e question** (`assets/themes/balisage.json`). `bonneReponse` compte à partir de 0. Un test attend 20 questions : adaptez-le.
3. **Le score pendant le quiz** (`lib/ecrans/quiz_ecran.dart`). Affichez `_partie.score` dans la barre du haut, avec le paramètre `actions` de `AppBar`.

Après chaque exercice, relancez `flutter test`.
