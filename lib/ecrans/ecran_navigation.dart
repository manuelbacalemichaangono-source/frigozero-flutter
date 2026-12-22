import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../outils/couleurs_app.dart';
import '../providers/frigo_provider.dart';
import 'ecran_accueil.dart';
import 'ecran_frigo.dart';
import 'ecran_notifications.dart';
import 'ecran_scanner.dart';
import 'ecran_reglages.dart';

// Écran principal : AppBar + contenu des onglets (TabBarView) + barre d'onglets en bas (TabBar)
class EcranNavigation extends StatefulWidget {
  const EcranNavigation({super.key});

  @override
  State<EcranNavigation> createState() => _EcranNavigationState();
}

// SingleTickerProviderStateMixin fournit le « vsync » dont le TabController a besoin pour l'animation
class _EcranNavigationState extends State<EcranNavigation>
    with SingleTickerProviderStateMixin {
  late TabController _controleurOnglets; // coordonne TabBar et TabBarView

  @override
  void initState() {
    super.initState();
    _controleurOnglets = TabController(length: 3, vsync: this); // 3 onglets
  }

  @override
  void dispose() {
    _controleurOnglets.dispose();
    super.dispose();
  }

  // Navigation par pile : ouvre Réglages PAR-DESSUS les onglets
  void _ouvrirReglages() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const EcranReglages()),
    );
  }

  void _ouvrirNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const EcranNotifications()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // nombre de produits qui expirent aujourd'hui ou demain (pastille rouge sur la cloche)
    final frigo = context.watch<FrigoProvider>();
    final int urgents = frigo.expirantEntre(0, 1).length;

    return Scaffold(
      // ---------- Barre du haut ----------
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text(
          'Bienvenue sur FrigoZéro',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: CouleursApp.texte),
        ),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: urgents > 0,
              label: Text('$urgents'),
              backgroundColor: const Color(0xFFD9534F),
              child: const Icon(Icons.notifications_outlined),
            ),
            color: CouleursApp.principale,
            tooltip: 'Notifications',
            onPressed: _ouvrirNotifications,
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            color: CouleursApp.principale,
            tooltip: 'Réglages',
            onPressed: _ouvrirReglages,
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: CouleursApp.bordure),
        ),
      ),

      // ---------- Contenu : un écran par onglet ----------
      body: TabBarView(
        controller: _controleurOnglets,
        physics: const NeverScrollableScrollPhysics(), // évite de glisser par erreur pendant le scan
        children: const [
          EcranAccueil(),
          EcranFrigo(),
          EcranScanner(),
        ],
      ),

      // ---------- Barre d'onglets en bas (modèle B) ----------
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: CouleursApp.bordure)),
        ),
        child: SafeArea(
          child: TabBar(
            controller: _controleurOnglets,
            labelColor: CouleursApp.principale,
            unselectedLabelColor: CouleursApp.texteSecondaire,
            labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            unselectedLabelStyle: const TextStyle(fontSize: 12),
            dividerColor: Colors.transparent,
            indicator: BoxDecoration(
              color: CouleursApp.principaleClaire,
              borderRadius: BorderRadius.circular(16),
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            tabs: const [
              Tab(icon: Icon(Icons.home_outlined), text: 'Accueil'),
              Tab(icon: Icon(Icons.kitchen_outlined), text: 'Mon frigo'),
              Tab(icon: Icon(Icons.qr_code_scanner), text: 'Scanner'),
            ],
          ),
        ),
      ),
    );
  }
}
