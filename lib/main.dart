import 'package:material_ui/material_ui.dart';

import 'ecrans/accueil_ecran.dart';
import 'services/suivi.dart';

/// Point d'entrée, comme `public static void main` en Java.
Future<void> main() async {
  // Nécessaire pour lire le stockage du téléphone avant runApp.
  WidgetsFlutterBinding.ensureInitialized();
  runApp(PermisCotierApp(await Suivi.charger()));
}

class PermisCotierApp extends StatelessWidget {
  final Suivi suivi;
  const PermisCotierApp(this.suivi, {super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Permis côtier',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B4F6C)),
        useMaterial3: true,
      ),
      home: AccueilEcran(suivi),
    );
  }
}
