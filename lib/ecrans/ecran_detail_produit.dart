import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../modeles/produit.dart';
import '../outils/couleurs_app.dart';
import '../outils/outils_dates.dart';
import '../providers/frigo_provider.dart';
import '../widgets/badge_peremption.dart';
import '../widgets/image_produit.dart';
import 'ecran_propositions.dart';

// Écran ouvert par-dessus les onglets (Navigator.push) quand on appuie sur un produit
class EcranDetailProduit extends StatelessWidget {
  final Produit produit; // paramètre reçu par le constructeur (transmission entre écrans)

  const EcranDetailProduit({super.key, required this.produit});

  // Boîte de confirmation avant de retirer le produit du frigo
  Future<void> _confirmerRetrait(BuildContext context, Produit p) async {
    final bool? confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Retirer du frigo ?'),
        content: Text('« ${p.nom} » sera supprimé de la liste.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Retirer', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirme == true && context.mounted) {
      await context.read<FrigoProvider>().retirer(p); // gestion de l'état + SQLite
      if (context.mounted) Navigator.pop(context); // retour à la liste
    }
  }

  @override
  Widget build(BuildContext context) {
    // On relit le produit dans le Provider : l'écran se met à jour s'il change (ex. prix réduit)
    final Produit p = context.watch<FrigoProvider>().parId(produit.id) ?? produit;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text('Détail du produit', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ---------- Photo ----------
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: CouleursApp.principaleClaire,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: ImageProduit(
              imageUrl: p.imageUrl,
              imageAsset: p.imageAsset,
              taille: 170,
              rayon: 8,
            ),
          ),
          const SizedBox(height: 14),

          // ---------- Nom, marque, code-barres ----------
          Text(
            p.nom,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: CouleursApp.texte),
          ),
          if (p.marque.isNotEmpty)
            Text(
              '${p.marque} · ${p.categorie}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: CouleursApp.texteSecondaire),
            ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.qr_code_2, size: 20, color: CouleursApp.texteSecondaire),
              const SizedBox(width: 6),
              Text(
                p.codeBarre.isEmpty ? 'Sans code-barres' : p.codeBarre,
                style: const TextStyle(letterSpacing: 2, fontFamily: 'monospace'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ---------- Informations ----------
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: CouleursApp.bordure),
            ),
            child: Column(
              children: [
                _ligneInfo('Date de péremption',
                    Text(OutilsDates.longue(p.datePeremption), style: const TextStyle(fontWeight: FontWeight.w600))),
                const Divider(height: 1, color: CouleursApp.bordure),
                _ligneInfo('Temps restant', BadgePeremption(jours: p.joursRestants)),
                const Divider(height: 1, color: CouleursApp.bordure),
                _ligneInfo('Catégorie', Text(p.categorie, style: const TextStyle(fontWeight: FontWeight.w600))),
                if (p.prix != null) ...[
                  const Divider(height: 1, color: CouleursApp.bordure),
                  _ligneInfo('Prix',
                      Text('${p.prix!.toStringAsFixed(2)} DH', style: const TextStyle(fontWeight: FontWeight.w600))),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ---------- Bouton Propositions ----------
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: CouleursApp.principale,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              icon: const Icon(Icons.lightbulb_outline),
              label: const Text('Voir les propositions', style: TextStyle(fontSize: 15)),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => EcranPropositions(produit: p)),
              ),
            ),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: () => _confirmerRetrait(context, p),
            child: const Text('Retirer du frigo', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  // Une ligne « libellé ............ valeur »
  Widget _ligneInfo(String libelle, Widget valeur) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Text(libelle, style: const TextStyle(color: CouleursApp.texteSecondaire)),
          const SizedBox(width: 12),
          Expanded(child: Align(alignment: Alignment.centerRight, child: valeur)),
        ],
      ),
    );
  }
}