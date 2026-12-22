import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../modeles/produit.dart';
import '../outils/couleurs_app.dart';
import '../providers/frigo_provider.dart';
import '../widgets/carte_produit.dart';
import '../widgets/puce_filtre.dart';
import 'ecran_detail_produit.dart';

// Onglet 2 : tous les produits du frigo, avec recherche et filtre par catégorie
class EcranFrigo extends StatefulWidget {
  const EcranFrigo({super.key});

  @override
  State<EcranFrigo> createState() => _EcranFrigoState();
}

class _EcranFrigoState extends State<EcranFrigo> {
  String _recherche = '';       // texte tapé dans la barre de recherche
  String _categorie = 'Tous';   // catégorie sélectionnée
  final ScrollController _defilement = ScrollController();

  @override
  void dispose() {
    _defilement.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final frigo = context.watch<FrigoProvider>(); // état partagé

    if (frigo.chargement) {
      return const Center(child: CircularProgressIndicator());
    }

    // Filtrage : catégorie + recherche (nom ou marque)
    final List<Produit> liste = frigo.produits.where((p) {
      final bonneCategorie = _categorie == 'Tous' || p.categorie == _categorie;
      final texte = _recherche.toLowerCase();
      final bonneRecherche = texte.isEmpty ||
          p.nom.toLowerCase().contains(texte) ||
          p.marque.toLowerCase().contains(texte);
      return bonneCategorie && bonneRecherche;
    }).toList();

    return Scrollbar(
      controller: _defilement,
      thumbVisibility: true, // barre toujours visible
      thickness: 6,
      radius: const Radius.circular(8),
      child: ListView(
      controller: _defilement,
      padding: const EdgeInsets.fromLTRB(16, 16, 20, 24),
      children: [
        // ---------- Barre de recherche ----------
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: CouleursApp.bordure),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 3)),
            ],
          ),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Rechercher un produit…',
              prefixIcon: Icon(Icons.search, color: CouleursApp.principale),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 14),
            ),
            onChanged: (valeur) => setState(() => _recherche = valeur),
          ),
        ),
        const SizedBox(height: 14),

        // ---------- Filtres par catégorie (toutes visibles, sur plusieurs lignes) ----------
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ['Tous', ...Produit.categories].map((c) {
            return PuceFiltre(
              libelle: c,
              selectionnee: c == _categorie,
              onTap: () => setState(() => _categorie = c),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),

        // ---------- Liste ----------
        if (liste.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 60),
            child: Column(
              children: [
                Icon(Icons.kitchen_outlined, size: 60, color: CouleursApp.bordure),
                SizedBox(height: 8),
                Text('Aucun produit',
                    style: TextStyle(color: CouleursApp.texteSecondaire, fontSize: 16)),
                Text('Ajoutez-en depuis l\'onglet Scanner',
                    style: TextStyle(color: CouleursApp.texteSecondaire)),
              ],
            ),
          )
        else
          ...liste.map(
            (p) => CarteProduit(
              produit: p,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => EcranDetailProduit(produit: p)),
              ),
            ),
          ),
      ],
      ),
    );
  }
}
