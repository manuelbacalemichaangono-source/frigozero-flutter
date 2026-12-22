import '../modeles/produit.dart';

// TheMealDB est en anglais : on traduit le produit en un ingrédient anglais
class TraductionIngredients {
  // mot-clé trouvé dans le nom du produit -> ingrédient TheMealDB
  static const Map<String, String> _motsCles = {
    'lait concentré': 'condensed milk',
    'yaourt': 'yogurt',
    'fromage': 'cheese',
    'crème': 'double cream',
    'beurre': 'butter',
    'lait': 'milk',
    'orange': 'orange',
    'citron': 'lemon',
    'pomme': 'apple',
    'chocolat': 'chocolate',
    'biscuit': 'digestive biscuits',
    'thon': 'tuna',
    'sardine': 'sardines',
    'tomate': 'tomatoes',
    'maïs': 'sweetcorn',
    'pois chiche': 'chickpeas',
    'confiture': 'strawberries',
    'gaufrette': 'chocolate',
    'madeleine': 'butter',
    'chips': 'potatoes',
    'concentré de tomate': 'tomatoes',
    'oeuf': 'egg',
    'œuf': 'egg',
  };

  // ingrédient par défaut selon la catégorie
  static const Map<String, String> _parCategorie = {
    'Laitiers': 'milk',
    'Boissons': 'orange',
    'Biscuits': 'chocolate',
    'Conserves': 'tomatoes',
    'Autres': 'milk',
  };

  static String pourApi(Produit p) {
    final nom = p.nom.toLowerCase();
    for (final entree in _motsCles.entries) {
      if (nom.contains(entree.key)) return entree.value;
    }
    return _parCategorie[p.categorie] ?? 'milk';
  }
}
