import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'ecrans/ecran_navigation.dart';
import 'outils/couleurs_app.dart';
import 'providers/frigo_provider.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // obligatoire avant un await dans main
  await NotificationService.initialiser();    // prépare les notifications

  runApp(
    // Provider : l'état du frigo est accessible depuis tous les écrans
    ChangeNotifierProvider(
      create: (context) => FrigoProvider()..charger(), // charge les produits depuis SQLite
      child: const FrigoZeroApp(),
    ),
  );
}

class FrigoZeroApp extends StatelessWidget {
  const FrigoZeroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FrigoZéro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: CouleursApp.principale),
        scaffoldBackgroundColor: CouleursApp.fond,
      ),
      home: const EcranNavigation(), // écran de départ : les 3 onglets
    );
  }
}