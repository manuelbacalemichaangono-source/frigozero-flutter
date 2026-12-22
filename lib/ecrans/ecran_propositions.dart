import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../modeles/produit.dart';
import '../modeles/recette.dart';
import '../outils/couleurs_app.dart';
import '../outils/outils_dates.dart';
import '../outils/recettes_locales.dart';
import '../outils/traduction_ingredients.dart';
import '../providers/frigo_provider.dart';
import '../services/api_service.dart';
import '../widgets/badge_peremption.dart';
import '../widgets/image_produit.dart';

// Écran des propositions pour UN produit : Recette, Prix réduit, Publicité, Don
class EcranPropositions extends StatelessWidget {
  final Produit produit;

  const EcranPropositions({super.key, required this.produit});

  @override
  Widget build(BuildContext context) {
    final Produit p = context.watch<FrigoProvider>().parId(produit.id) ?? produit;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text('Propositions', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ---------- Rappel du produit ----------
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: CouleursApp.principaleClaire,
              borderRadius: BorderRadius.circular(8),
              border: const Border(left: BorderSide(color: CouleursApp.principale, width: 4)),
            ),
            child: Row(
              children: [
                ImageProduit(imageUrl: p.imageUrl, imageAsset: p.imageAsset, taille: 46, rayon: 6),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.nom, style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text('Expire le ${OutilsDates.courte(p.datePeremption)}',
                          style: const TextStyle(fontSize: 12, color: CouleursApp.texteSecondaire)),
                    ],
                  ),
                ),
                BadgePeremption(jours: p.joursRestants),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('Que faire de ce produit ?',
              style: TextStyle(color: CouleursApp.texteSecondaire, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),

          // ---------- Les 4 propositions ----------
          _CarteProposition(
            icone: Icons.restaurant_menu,
            titre: 'Recette',
            description: 'Idées de recettes avec ce produit',
            onTap: () => _ouvrirRecettes(context, p),
          ),
          _CarteProposition(
            icone: Icons.sell_outlined,
            titre: 'Prix réduit',
            description: 'Réduction conseillée : -${pourcentageReduction(p.joursRestants)} %',
            onTap: () => _ouvrirPrixReduit(context, p),
          ),
          _CarteProposition(
            icone: Icons.campaign_outlined,
            titre: 'Publicité',
            description: 'Créer une annonce à partager',
            onTap: () => _ouvrirTexte(context, 'Annonce', _texteAnnonce(p)),
          ),
          _CarteProposition(
            icone: Icons.volunteer_activism_outlined,
            titre: 'Don',
            description: 'Proposer à un voisin ou une association',
            onTap: () => _ouvrirTexte(context, 'Message de don', _texteDon(p)),
          ),
        ],
      ),
    );
  }

  // Réduction conseillée selon les jours restants
  static int pourcentageReduction(int jours) {
    if (jours <= 1) return 50;
    if (jours <= 3) return 30;
    if (jours <= 7) return 20;
    return 10;
  }

  String _texteAnnonce(Produit p) {
    final marque = p.marque.isNotEmpty ? ' (${p.marque})' : '';
    final prix = p.prix != null ? ' à ${p.prix!.toStringAsFixed(2)} DH seulement' : '';
    return 'PROMO 🔥 ${p.nom}$marque$prix !\n'
        'À consommer avant le ${OutilsDates.courte(p.datePeremption)}.\n'
        'Profitez-en, quantités limitées !';
  }

  String _texteDon(Produit p) {
    return 'Bonjour 👋 Je donne : ${p.nom}, encore bon jusqu\'au '
        '${OutilsDates.courte(p.datePeremption)}.\n'
        'Plutôt que de le jeter, il peut servir à quelqu\'un. Qui est intéressé ? 🤝';
  }

  // ---------- Proposition 1 : recettes (API TheMealDB) ----------
  void _ouvrirRecettes(BuildContext context, Produit p) {
    final ingredient = TraductionIngredients.pourApi(p);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: CouleursApp.fond,
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: _ListeRecettes(ingredient: ingredient),
      ),
    );
  }

  // ---------- Proposition 2 : prix réduit ----------
  void _ouvrirPrixReduit(BuildContext context, Produit p) {
    final pourcentage = pourcentageReduction(p.joursRestants);
    final controleurPrix =
        TextEditingController(text: p.prix != null ? p.prix!.toStringAsFixed(2) : '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (contexteFeuille) => Padding(
        // remonte la feuille au-dessus du clavier
        padding: EdgeInsets.only(bottom: MediaQuery.of(contexteFeuille).viewInsets.bottom),
        child: StatefulBuilder(
          builder: (contexteFeuille, setStateFeuille) {
            final prixActuel = double.tryParse(controleurPrix.text.replaceAll(',', '.'));
            final nouveauPrix = prixActuel == null ? null : prixActuel * (100 - pourcentage) / 100;
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Prix réduit',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(
                    'Le produit expire dans ${p.joursRestants < 0 ? 0 : p.joursRestants} jour(s) : '
                    'réduction conseillée de $pourcentage %.',
                    style: const TextStyle(color: CouleursApp.texteSecondaire),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: controleurPrix,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Prix actuel (DH)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setStateFeuille(() {}),
                  ),
                  const SizedBox(height: 14),
                  if (nouveauPrix != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: CouleursApp.principaleClaire,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Nouveau prix : ${nouveauPrix.toStringAsFixed(2)} DH',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold, color: CouleursApp.principale),
                      ),
                    ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CouleursApp.principale,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(46),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: nouveauPrix == null
                        ? null
                        : () async {
                            await context.read<FrigoProvider>().modifierPrix(p, nouveauPrix);
                            if (contexteFeuille.mounted) Navigator.pop(contexteFeuille);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Nouveau prix enregistré : ${nouveauPrix.toStringAsFixed(2)} DH')),
                              );
                            }
                          },
                    child: const Text('Appliquer ce prix'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ---------- Propositions 3 et 4 : texte à copier / partager ----------
  void _ouvrirTexte(BuildContext context, String titre, String texte) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      builder: (contexteFeuille) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(titre, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: CouleursApp.fond,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: CouleursApp.bordure),
              ),
              child: Text(texte, style: const TextStyle(fontSize: 15, height: 1.4)),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.copy),
                    label: const Text('Copier'),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: texte));
                      if (contexteFeuille.mounted) {
                        ScaffoldMessenger.of(contexteFeuille).showSnackBar(
                          const SnackBar(content: Text('Texte copié')),
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CouleursApp.principale,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.share),
                    label: const Text('Partager'),
                    // Fonctionnalité native : feuille de partage du téléphone (WhatsApp, SMS…)
                    onPressed: () => Share.share(texte),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Carte cliquable d'une proposition
class _CarteProposition extends StatelessWidget {
  final IconData icone;
  final String titre;
  final String description;
  final VoidCallback onTap;

  const _CarteProposition({
    required this.icone,
    required this.titre,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CouleursApp.bordure),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [CouleursApp.principaleClaire, Color(0xFFD3E3F5)]),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icone, color: CouleursApp.principale),
        ),
        title: Text(titre, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(description),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

// Liste des recettes chargées depuis l'API (FutureBuilder)
class _ListeRecettes extends StatelessWidget {
  final String ingredient;

  const _ListeRecettes({required this.ingredient});

  // API TheMealDB ; si pas d'Internet ou aucun résultat : recettes enregistrées dans l'appli
  Future<List<Recette>> _chargerRecettes() async {
    try {
      final recettes = await ApiService.rechercherRecettes(ingredient);
      if (recettes.isNotEmpty) return recettes;
    } catch (e) {
      debugPrint('API recettes indisponible : $e');
    }
    return RecettesLocales.pour(ingredient);
  }

  // Vignette : photo de l'API ou emoji de la recette locale
  Widget _vignette(Recette r, double taille) {
    final emoji = Container(
      width: taille,
      height: taille,
      alignment: Alignment.center,
      color: CouleursApp.principaleClaire,
      child: Text(r.emoji, style: TextStyle(fontSize: taille * 0.5)),
    );
    if (r.image.isEmpty) return emoji;
    return Image.network(r.image, width: taille, height: taille, fit: BoxFit.cover,
        errorBuilder: (context, erreur, pile) => emoji);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 12),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(color: CouleursApp.bordure, borderRadius: BorderRadius.circular(2)),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Text('Recettes avec « $ingredient »',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: FutureBuilder<List<Recette>>(
            future: _chargerRecettes(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final recettes = snapshot.data ?? [];
              if (recettes.isEmpty) {
                return const Center(child: Text('Aucune recette trouvée pour ce produit.'));
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                itemCount: recettes.length,
                itemBuilder: (context, i) {
                  final r = recettes[i];
                  return Card(
                    elevation: 0,
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: CouleursApp.bordure),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: _vignette(r, 54),
                      ),
                      title: Text(r.titre),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _afficherDetailRecette(context, r),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // Détail d'une recette (2e appel à l'API)
  void _afficherDetailRecette(BuildContext context, Recette recette) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(recette.titre),
        content: SizedBox(
          width: double.maxFinite,
          child: FutureBuilder<Recette?>(
            future: recette.instructions.isNotEmpty
                ? Future.value(recette)                // recette locale : déjà complète
                : ApiService.detailRecette(recette.id), // recette de l'API : 2e appel
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()));
              }
              final detail = snapshot.data;
              if (detail == null) return const Text('Détail indisponible.');
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: detail.image.isEmpty
                          ? Container(
                              height: 120,
                              width: double.infinity,
                              alignment: Alignment.center,
                              color: CouleursApp.principaleClaire,
                              child: Text(detail.emoji, style: const TextStyle(fontSize: 60)),
                            )
                          : Image.network(detail.image, height: 150, width: double.infinity, fit: BoxFit.cover,
                              errorBuilder: (context, erreur, pile) => const SizedBox(height: 10)),
                    ),
                    const SizedBox(height: 10),
                    const Text('Ingrédients', style: TextStyle(fontWeight: FontWeight.bold)),
                    ...detail.ingredients.map((e) => Text('• $e')),
                    const SizedBox(height: 10),
                    const Text('Préparation', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(detail.instructions),
                  ],
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer')),
        ],
      ),
    );
  }
}
