import '../modeles/recette.dart';

// Recettes enregistrées dans l'application : utilisées quand l'API TheMealDB
// ne répond pas (pas d'Internet). Clé = ingrédient (le même que pour l'API).
class RecettesLocales {
  static const Map<String, List<Recette>> _recettes = {
    'milk': [
      Recette(id: 'local_crepes', titre: 'Crêpes maison', image: '', emoji: '🥞',
          ingredients: ['500 ml de lait', '250 g de farine', '3 œufs', '1 pincée de sel', '2 c. à soupe de sucre'],
          instructions: 'Mélanger la farine, le sucre et le sel. Ajouter les œufs puis le lait petit à petit. '
              'Laisser reposer 30 min. Cuire les crêpes dans une poêle chaude légèrement huilée.'),
      Recette(id: 'local_riz_lait', titre: 'Riz au lait', image: '', emoji: '🍚',
          ingredients: ['1 L de lait', '120 g de riz rond', '80 g de sucre', '1 bâton de cannelle'],
          instructions: 'Porter le lait à ébullition avec la cannelle. Ajouter le riz et cuire 35 min à feu doux '
              'en remuant. Ajouter le sucre en fin de cuisson. Servir tiède ou froid.'),
    ],
    'yogurt': [
      Recette(id: 'local_gateau_yaourt', titre: 'Gâteau au yaourt', image: '', emoji: '🍰',
          ingredients: ['1 yaourt', '2 pots de sucre', '3 pots de farine', '3 œufs', '½ pot d\'huile', '1 sachet de levure'],
          instructions: 'Mélanger le yaourt et le sucre, ajouter les œufs, la farine, la levure puis l\'huile. '
              'Verser dans un moule et cuire 35 min à 180 °C.'),
      Recette(id: 'local_smoothie', titre: 'Smoothie fraise-yaourt', image: '', emoji: '🥤',
          ingredients: ['2 yaourts', '200 g de fraises', '1 c. à soupe de miel', 'quelques glaçons'],
          instructions: 'Mixer tous les ingrédients jusqu\'à obtenir un mélange lisse. Servir bien frais.'),
    ],
    'cheese': [
      Recette(id: 'local_omelette', titre: 'Omelette au fromage', image: '', emoji: '🍳',
          ingredients: ['3 œufs', '60 g de fromage', 'sel, poivre', '1 noix de beurre'],
          instructions: 'Battre les œufs avec le sel et le poivre. Cuire dans le beurre chaud, ajouter le fromage, '
              'plier l\'omelette et servir.'),
    ],
    'double cream': [
      Recette(id: 'local_pates_creme', titre: 'Pâtes à la crème', image: '', emoji: '🍝',
          ingredients: ['250 g de pâtes', '20 cl de crème', '1 oignon', 'fromage râpé'],
          instructions: 'Cuire les pâtes. Faire revenir l\'oignon, ajouter la crème et chauffer 2 min. '
              'Mélanger avec les pâtes et parsemer de fromage.'),
    ],
    'condensed milk': [
      Recette(id: 'local_flan', titre: 'Flan au lait concentré', image: '', emoji: '🍮',
          ingredients: ['1 boîte de lait concentré', '400 ml de lait', '4 œufs', 'caramel'],
          instructions: 'Mixer le lait concentré, le lait et les œufs. Verser sur le caramel et cuire 45 min '
              'au bain-marie à 180 °C. Laisser refroidir avant de démouler.'),
    ],
    'butter': [
      Recette(id: 'local_sables', titre: 'Sablés au beurre', image: '', emoji: '🍪',
          ingredients: ['125 g de beurre', '100 g de sucre', '250 g de farine', '1 œuf'],
          instructions: 'Mélanger le beurre mou et le sucre, ajouter l\'œuf puis la farine. Étaler, découper '
              'et cuire 12 min à 180 °C.'),
    ],
    'orange': [
      Recette(id: 'local_salade_orange', titre: 'Salade d\'oranges à la cannelle', image: '', emoji: '🍊',
          ingredients: ['4 oranges', '1 c. à café de cannelle', 'eau de fleur d\'oranger', '1 c. à soupe de sucre'],
          instructions: 'Peler et trancher les oranges. Arroser de fleur d\'oranger, saupoudrer de sucre '
              'et de cannelle. Servir frais.'),
      Recette(id: 'local_gateau_orange', titre: 'Gâteau à l\'orange', image: '', emoji: '🎂',
          ingredients: ['20 cl de jus d\'orange', '3 œufs', '150 g de sucre', '250 g de farine', '1 sachet de levure'],
          instructions: 'Fouetter les œufs et le sucre, ajouter le jus puis la farine et la levure. '
              'Cuire 35 min à 180 °C.'),
    ],
    'apple': [
      Recette(id: 'local_compote', titre: 'Compote de pommes', image: '', emoji: '🍎',
          ingredients: ['4 pommes', '10 cl de jus de pomme', '1 c. à café de cannelle'],
          instructions: 'Couper les pommes en morceaux, cuire 20 min avec le jus et la cannelle, puis écraser.'),
    ],
    'lemon': [
      Recette(id: 'local_citronnade', titre: 'Citronnade maison', image: '', emoji: '🍋',
          ingredients: ['3 citrons', '1 L d\'eau', '80 g de sucre', 'menthe'],
          instructions: 'Presser les citrons, mélanger avec l\'eau et le sucre, ajouter la menthe. Servir frais.'),
    ],
    'chocolate': [
      Recette(id: 'local_mousse', titre: 'Mousse au chocolat', image: '', emoji: '🍫',
          ingredients: ['200 g de chocolat', '6 œufs', '1 pincée de sel'],
          instructions: 'Faire fondre le chocolat. Ajouter les jaunes, puis les blancs montés en neige avec le sel. '
              'Réserver 4 h au frais.'),
      Recette(id: 'local_tiramisu', titre: 'Tiramisu aux biscuits', image: '', emoji: '🍰',
          ingredients: ['1 paquet de biscuits', '250 g de mascarpone', '3 œufs', '80 g de sucre', 'café', 'cacao'],
          instructions: 'Tremper les biscuits dans le café. Alterner couches de biscuits et de crème '
              '(mascarpone, jaunes, sucre, blancs en neige). Saupoudrer de cacao et réserver 6 h.'),
    ],
    'tuna': [
      Recette(id: 'local_salade_thon', titre: 'Salade de thon', image: '', emoji: '🥗',
          ingredients: ['1 boîte de thon', '2 tomates', '1 oignon', '100 g de maïs', 'huile d\'olive, citron'],
          instructions: 'Couper les légumes, ajouter le thon émietté et le maïs. Assaisonner avec l\'huile et le citron.'),
    ],
    'sardines': [
      Recette(id: 'local_tartines_sardines', titre: 'Tartines aux sardines', image: '', emoji: '🥪',
          ingredients: ['1 boîte de sardines', 'pain', '1 tomate', 'cumin, citron'],
          instructions: 'Écraser les sardines avec le cumin et le citron. Tartiner sur le pain grillé '
              'et ajouter des rondelles de tomate.'),
    ],
    'tomatoes': [
      Recette(id: 'local_chakchouka', titre: 'Chakchouka', image: '', emoji: '🍳',
          ingredients: ['2 c. à soupe de concentré de tomate', '2 poivrons', '1 oignon', '4 œufs', 'cumin, paprika'],
          instructions: 'Faire revenir l\'oignon et les poivrons, ajouter le concentré dilué et les épices. '
              'Casser les œufs dessus, couvrir et cuire 8 min.'),
    ],
    'chickpeas': [
      Recette(id: 'local_houmous', titre: 'Houmous', image: '', emoji: '🫘',
          ingredients: ['1 boîte de pois chiches', '2 c. à soupe de tahini', '1 citron', '1 gousse d\'ail', 'huile d\'olive'],
          instructions: 'Mixer tous les ingrédients en ajoutant un peu d\'eau jusqu\'à obtenir une crème lisse.'),
    ],
    'sweetcorn': [
      Recette(id: 'local_salade_mais', titre: 'Salade de maïs', image: '', emoji: '🌽',
          ingredients: ['1 boîte de maïs', '1 concombre', '2 tomates', 'vinaigrette'],
          instructions: 'Égoutter le maïs, couper les légumes en dés et mélanger avec la vinaigrette.'),
    ],
    'strawberries': [
      Recette(id: 'local_yaourt_confiture', titre: 'Verrines yaourt-confiture', image: '', emoji: '🍓',
          ingredients: ['2 yaourts', '4 c. à soupe de confiture', 'biscuits émiettés'],
          instructions: 'Dans des verres, alterner biscuits émiettés, yaourt et confiture. Servir frais.'),
    ],
  };

  // Recettes pour l'ingrédient demandé (sinon des recettes au lait)
  static List<Recette> pour(String ingredient) => _recettes[ingredient] ?? _recettes['milk']!;
}
