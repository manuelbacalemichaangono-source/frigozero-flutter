// Un produit rangé dans le frigo (enregistré dans SQLite)
class Produit {
  final int? id;                 // identifiant SQLite (null avant l'enregistrement)
  final String codeBarre;
  final String nom;
  final String marque;
  final String categorie;
  final String? imageUrl;        // image venant d'Open Food Facts (Internet)
  final String? imageAsset;      // image locale (assets/images/...)
  final DateTime datePeremption;
  final double? prix;            // facultatif (utile pour la proposition « Prix réduit »)

  // Catégories de produits emballés gérées par l'application
  static const List<String> categories = ['Laitiers', 'Boissons', 'Biscuits', 'Conserves', 'Autres'];

  const Produit({
    this.id,
    required this.codeBarre,
    required this.nom,
    this.marque = '',
    this.categorie = 'Autres',
    this.imageUrl,
    this.imageAsset,
    required this.datePeremption,
    this.prix,
  });

  // Nombre de jours avant la péremption (négatif = déjà expiré)
  int get joursRestants {
    final maintenant = DateTime.now();
    final aujourdhui = DateTime.utc(maintenant.year, maintenant.month, maintenant.day);
    final date = DateTime.utc(datePeremption.year, datePeremption.month, datePeremption.day);
    return date.difference(aujourdhui).inDays;
  }

  // Copie du produit avec quelques valeurs changées
  Produit copyWith({int? id, double? prix}) {
    return Produit(
      id: id ?? this.id,
      codeBarre: codeBarre,
      nom: nom,
      marque: marque,
      categorie: categorie,
      imageUrl: imageUrl,
      imageAsset: imageAsset,
      datePeremption: datePeremption,
      prix: prix ?? this.prix,
    );
  }

  // Objet -> Map (pour enregistrer une ligne dans SQLite)
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'code_barre': codeBarre,
      'nom': nom,
      'marque': marque,
      'categorie': categorie,
      'image_url': imageUrl,
      'image_asset': imageAsset,
      'date_peremption': datePeremption.toIso8601String(),
      'prix': prix,
    };
  }

  // Map (ligne SQLite) -> objet
  factory Produit.fromMap(Map<String, dynamic> map) {
    return Produit(
      id: map['id'] as int?,
      codeBarre: (map['code_barre'] ?? '') as String,
      nom: (map['nom'] ?? '') as String,
      marque: (map['marque'] ?? '') as String,
      categorie: (map['categorie'] ?? 'Autres') as String,
      imageUrl: map['image_url'] as String?,
      imageAsset: map['image_asset'] as String?,
      datePeremption: DateTime.parse(map['date_peremption'] as String),
      prix: (map['prix'] as num?)?.toDouble(),
    );
  }
}