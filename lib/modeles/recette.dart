// Une recette reçue de l'API TheMealDB
class Recette {
  final String id;
  final String titre;
  final String image;
  final String instructions;       // vide dans la liste, rempli dans le détail
  final List<String> ingredients;  // idem
  final String emoji;              // utilisé pour les recettes locales (sans photo)

  const Recette({
    required this.id,
    required this.titre,
    required this.image,
    this.instructions = '',
    this.ingredients = const [],
    this.emoji = '🍽️',
  });

  // factory : JSON -> objet Recette
  factory Recette.fromJson(Map<String, dynamic> json) {
    // TheMealDB donne les ingrédients dans strIngredient1 … strIngredient20
    final List<String> ingredients = [];
    for (int i = 1; i <= 20; i++) {
      final ing = (json['strIngredient$i'] ?? '').toString().trim();
      final mesure = (json['strMeasure$i'] ?? '').toString().trim();
      if (ing.isNotEmpty) ingredients.add(mesure.isEmpty ? ing : '$mesure $ing');
    }

    return Recette(
      id: (json['idMeal'] ?? '').toString(),
      titre: (json['strMeal'] ?? '').toString(),
      image: (json['strMealThumb'] ?? '').toString(),
      instructions: (json['strInstructions'] ?? '').toString(),
      ingredients: ingredients,
    );
  }
}
