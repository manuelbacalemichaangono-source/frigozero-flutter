import 'dart:convert';                       // jsonDecode
import 'package:http/http.dart' as http;
import '../modeles/infos_produit.dart';
import '../modeles/recette.dart';

// Interaction avec les API (données distantes) : requêtes HTTP GET + parsing JSON
class ApiService {
  static const Duration _delaiMax = Duration(seconds: 10);
  static const Map<String, String> _entetes = {
    'User-Agent': 'FrigoZero/1.0 (projet TP Flutter)', // demandé par Open Food Facts
  };

  // ---------- Open Food Facts : produit à partir du code-barres ----------
  static Future<InfosProduit?> chercherProduit(String code) async {
    final url = Uri.https(
      'world.openfoodfacts.org',
      '/api/v2/product/$code.json',
      {'fields': 'product_name,product_name_fr,brands,image_front_url,categories_tags'},
    );
    final reponse = await http.get(url, headers: _entetes).timeout(_delaiMax);
    if (reponse.statusCode != 200) return null; // 404 = produit inconnu

    final Map<String, dynamic> donnees = jsonDecode(reponse.body); // { } -> Map
    if (donnees['status'] != 1 || donnees['product'] == null) return null;
    return InfosProduit.fromOpenFoodFacts(code, donnees['product'] as Map<String, dynamic>);
  }

  // ---------- TheMealDB : recettes contenant un ingrédient ----------
  static Future<List<Recette>> rechercherRecettes(String ingredient) async {
    final url = Uri.https('www.themealdb.com', '/api/json/v1/1/filter.php', {'i': ingredient});
    final reponse = await http.get(url).timeout(_delaiMax);
    if (reponse.statusCode != 200) {
      throw Exception('Erreur serveur : ${reponse.statusCode}');
    }
    final Map<String, dynamic> donnees = jsonDecode(reponse.body);
    final List<dynamic>? repas = donnees['meals'] as List<dynamic>?; // [ ] -> List
    if (repas == null) return [];
    return repas.map((e) => Recette.fromJson(e as Map<String, dynamic>)).toList();
  }

  // ---------- TheMealDB : détail d'une recette ----------
  static Future<Recette?> detailRecette(String id) async {
    final url = Uri.https('www.themealdb.com', '/api/json/v1/1/lookup.php', {'i': id});
    final reponse = await http.get(url).timeout(_delaiMax);
    if (reponse.statusCode != 200) return null;
    final Map<String, dynamic> donnees = jsonDecode(reponse.body);
    final List<dynamic>? repas = donnees['meals'] as List<dynamic>?;
    if (repas == null || repas.isEmpty) return null;
    return Recette.fromJson(repas.first as Map<String, dynamic>);
  }
}