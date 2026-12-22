import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../modeles/produit.dart';
import '../outils/couleurs_app.dart';
import '../providers/frigo_provider.dart';
import '../widgets/carte_produit.dart';
import 'ecran_detail_produit.dart';

// Écran ouvert avec l'icône 🔔 : produits qui expirent aujourd'hui ou demain
class EcranNotifications extends StatefulWidget {
  const EcranNotifications({super.key});

  @override
  State<EcranNotifications> createState() => _EcranNotificationsState();
}

class _EcranNotificationsState extends State<EcranNotifications> {
  int _jour = 0; // 0 = aujourd'hui, 1 = demain
  final ScrollController _defilement = ScrollController();

  @override
  void dispose() {
    _defilement.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final frigo = context.watch<FrigoProvider>();
    final List<Produit> aujourdhui = frigo.expirantEntre(0, 0);
    final List<Produit> demain = frigo.expirantEntre(1, 1);
    final List<Produit> liste = _jour == 0 ? aujourdhui : demain;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.w600)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: CouleursApp.bordure),
        ),
      ),
      body: Column(
        children: [
          // ---------- Boutons Aujourd'hui / Demain ----------
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(child: _bouton('Aujourd\'hui', 0, aujourdhui.length, Icons.today)),
                const SizedBox(width: 10),
                Expanded(child: _bouton('Demain', 1, demain.length, Icons.event)),
              ],
            ),
          ),

          // ---------- Liste ----------
          Expanded(
            child: liste.isEmpty
                ? const Center(
                    child: Icon(Icons.notifications_off_outlined, size: 70, color: CouleursApp.bordure),
                  )
                : Scrollbar(
                    controller: _defilement,
                    thumbVisibility: true,
                    thickness: 6,
                    radius: const Radius.circular(8),
                    child: ListView(
                      controller: _defilement,
                      padding: const EdgeInsets.fromLTRB(16, 8, 20, 24),
                      children: liste
                          .map((p) => CarteProduit(
                                produit: p,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => EcranDetailProduit(produit: p)),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // Bouton de sélection du jour (avec le nombre de produits)
  Widget _bouton(String texte, int jour, int nombre, IconData icone) {
    final selectionne = _jour == jour;
    return GestureDetector(
      onTap: () => setState(() => _jour = jour),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          gradient: selectionne
              ? const LinearGradient(colors: [CouleursApp.principale, Color(0xFF8FB8E3)])
              : null,
          color: selectionne ? null : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selectionne ? CouleursApp.principale : CouleursApp.bordure, width: 1.4),
          boxShadow: selectionne
              ? [BoxShadow(color: CouleursApp.principale.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icone, size: 18, color: selectionne ? Colors.white : CouleursApp.principale),
            const SizedBox(width: 6),
            Text(
              texte,
              style: TextStyle(
                color: selectionne ? Colors.white : CouleursApp.texte,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: selectionne ? Colors.white : CouleursApp.principaleClaire,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('$nombre',
                  style: const TextStyle(
                      color: CouleursApp.principale, fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}
