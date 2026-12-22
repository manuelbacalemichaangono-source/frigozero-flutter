// Informations d'un produit trouvées grâce à son code-barres
// (catalogue local ou API Open Food Facts). La date de péremption n'en fait pas partie :
// c'est l'utilisateur qui la saisit.
class InfosProduit {
  final String codeBarre;
  final String nom;
  final String marque;
  final String categorie;
  final String? imageUrl;
  final String? imageAsset;

  const InfosProduit({
    required this.codeBarre,
    required this.nom,
    this.marque = '',
    this.categorie = 'Autres',
    this.imageUrl,
    this.imageAsset,
  });

  // factory : transforme le JSON d'Open Food Facts en objet Dart (parsing / typage fort)
  factory InfosProduit.fromOpenFoodFacts(String code, Map<String, dynamic> json) {
    final String nomFr = (json['product_name_fr'] ?? '').toString();
    final String nom = nomFr.isNotEmpty ? nomFr : (json['product_name'] ?? 'Produit sans nom').toString();
    final String marques = (json['brands'] ?? '').toString();
    final List<dynamic> tags = (json['categories_tags'] as List<dynamic>?) ?? [];

    return InfosProduit(
      codeBarre: code,
      nom: nom,
      marque: marques.split(',').first.trim(), // on garde la première marque
      categorie: _categorieDepuisTags(tags.map((e) => e.toString()).toList()),
      imageUrl: json['image_front_url'] as String?,
    );
  }

  // Range le produit dans une de nos catégories à partir des catégories Open Food Facts
  static String _categorieDepuisTags(List<String> tags) {
    final texte = tags.join(' ');
    if (texte.contains('dairies') || texte.contains('milks') ||
        texte.contains('yogurts') || texte.contains('cheeses')) {
      return 'Laitiers';
    }
    if (texte.contains('beverages') || texte.contains('juices') ||
        texte.contains('sodas') || texte.contains('waters')) {
      return 'Boissons';
    }
    if (texte.contains('biscuits') || texte.contains('cookies') || texte.contains('snacks')) {
      return 'Biscuits';
    }
    if (texte.contains('canned')) return 'Conserves';
    return 'Autres';
  }
}