import '../modeles/infos_produit.dart';
import '../modeles/produit.dart';

// Catalogue des produits de démonstration (marques inventées, images dans assets/images/).
// Leurs codes-barres commencent par 200 : ils n'existent pas dans Open Food Facts,
// c'est donc ce catalogue qui les reconnaît.
class CatalogueLocal {
  // À augmenter quand la liste change : les produits de démo sont alors remplacés
  static const int versionDemo = 3;

  static const Map<String, InfosProduit> _produits = {
    '2001200300035': InfosProduit(
      codeBarre: '2001200300035',
      nom: 'Fromage frais nature',
      marque: 'Ferme d\'Ifrane',
      categorie: 'Laitiers',
      imageAsset: 'assets/images/fromage_frais.png',
    ),
    '2001200300127': InfosProduit(
      codeBarre: '2001200300127',
      nom: 'Yaourt nature',
      marque: 'Douceur d\'Atlas',
      categorie: 'Laitiers',
      imageAsset: 'assets/images/yaourt_nature.png',
    ),
    '2001200300028': InfosProduit(
      codeBarre: '2001200300028',
      nom: 'Yaourt à la fraise',
      marque: 'Douceur d\'Atlas',
      categorie: 'Laitiers',
      imageAsset: 'assets/images/yaourt_fraise.png',
    ),
    '2001200300011': InfosProduit(
      codeBarre: '2001200300011',
      nom: 'Lait demi-écrémé 1 L',
      marque: 'Douceur d\'Atlas',
      categorie: 'Laitiers',
      imageAsset: 'assets/images/lait_douceur_atlas.png',
    ),
    '2001200300110': InfosProduit(
      codeBarre: '2001200300110',
      nom: 'Lben 1 L',
      marque: 'Ferme d\'Ifrane',
      categorie: 'Laitiers',
      imageAsset: 'assets/images/lben.png',
    ),
    '2001200300141': InfosProduit(
      codeBarre: '2001200300141',
      nom: 'Yaourt à boire fraise',
      marque: 'Douceur d\'Atlas',
      categorie: 'Laitiers',
      imageAsset: 'assets/images/yaourt_a_boire.png',
    ),
    '2001200300202': InfosProduit(
      codeBarre: '2001200300202',
      nom: 'Crème fraîche épaisse',
      marque: 'Ferme d\'Ifrane',
      categorie: 'Laitiers',
      imageAsset: 'assets/images/creme_fraiche.png',
    ),
    '2001200300134': InfosProduit(
      codeBarre: '2001200300134',
      nom: 'Yaourt à la vanille',
      marque: 'Douceur d\'Atlas',
      categorie: 'Laitiers',
      imageAsset: 'assets/images/yaourt_vanille.png',
    ),
    '2001200300219': InfosProduit(
      codeBarre: '2001200300219',
      nom: 'Crème dessert chocolat',
      marque: 'Douceur d\'Atlas',
      categorie: 'Laitiers',
      imageAsset: 'assets/images/creme_dessert.png',
    ),
    '2001200300158': InfosProduit(
      codeBarre: '2001200300158',
      nom: 'Lait chocolaté 500 ml',
      marque: 'Douceur d\'Atlas',
      categorie: 'Laitiers',
      imageAsset: 'assets/images/lait_chocolat.png',
    ),
    '2001200300103': InfosProduit(
      codeBarre: '2001200300103',
      nom: 'Lait écrémé 1 L',
      marque: 'Douceur d\'Atlas',
      categorie: 'Laitiers',
      imageAsset: 'assets/images/lait_ecreme.png',
    ),
    '2001200300073': InfosProduit(
      codeBarre: '2001200300073',
      nom: 'Biscuits fourrés chocolat',
      marque: 'Croqui',
      categorie: 'Biscuits',
      imageAsset: 'assets/images/biscuits_chocolat.png',
    ),
    '2001200300097': InfosProduit(
      codeBarre: '2001200300097',
      nom: 'Lait entier 1 L',
      marque: 'Douceur d\'Atlas',
      categorie: 'Laitiers',
      imageAsset: 'assets/images/lait_entier.png',
    ),
    '2001200300059': InfosProduit(
      codeBarre: '2001200300059',
      nom: 'Jus d\'orange 1 L',
      marque: 'Verger du Souss',
      categorie: 'Boissons',
      imageAsset: 'assets/images/jus_orange.png',
    ),
    '2001200300226': InfosProduit(
      codeBarre: '2001200300226',
      nom: 'Madeleines nature',
      marque: 'Croqui',
      categorie: 'Biscuits',
      imageAsset: 'assets/images/madeleines.png',
    ),
    '2001200300233': InfosProduit(
      codeBarre: '2001200300233',
      nom: 'Beurre doux 250 g',
      marque: 'Ferme d\'Ifrane',
      categorie: 'Laitiers',
      imageAsset: 'assets/images/beurre.png',
    ),
    '2001200300240': InfosProduit(
      codeBarre: '2001200300240',
      nom: 'Fromage en portions',
      marque: 'Ferme d\'Ifrane',
      categorie: 'Laitiers',
      imageAsset: 'assets/images/fromage_portions.png',
    ),
    '2001200300257': InfosProduit(
      codeBarre: '2001200300257',
      nom: 'Jus de pomme 1 L',
      marque: 'Verger du Souss',
      categorie: 'Boissons',
      imageAsset: 'assets/images/jus_pomme.png',
    ),
    '2001200300264': InfosProduit(
      codeBarre: '2001200300264',
      nom: 'Gaufrettes vanille',
      marque: 'Croqui',
      categorie: 'Biscuits',
      imageAsset: 'assets/images/gaufrettes.png',
    ),
    '2001200300066': InfosProduit(
      codeBarre: '2001200300066',
      nom: 'Soda citron 33 cl',
      marque: 'Fizz Atlas',
      categorie: 'Boissons',
      imageAsset: 'assets/images/soda_citron.png',
    ),
    '2001200300189': InfosProduit(
      codeBarre: '2001200300189',
      nom: 'Biscuits enrobés chocolat',
      marque: 'Croqui',
      categorie: 'Biscuits',
      imageAsset: 'assets/images/biscuits_enrobes.png',
    ),
    '2001200300271': InfosProduit(
      codeBarre: '2001200300271',
      nom: 'Jus multifruits 1 L',
      marque: 'Verger du Souss',
      categorie: 'Boissons',
      imageAsset: 'assets/images/jus_multifruits.png',
    ),
    '2001200300288': InfosProduit(
      codeBarre: '2001200300288',
      nom: 'Thé glacé pêche 33 cl',
      marque: 'Fizz Atlas',
      categorie: 'Boissons',
      imageAsset: 'assets/images/the_glace.png',
    ),
    '2001200300295': InfosProduit(
      codeBarre: '2001200300295',
      nom: 'Chips nature',
      marque: 'Croqui',
      categorie: 'Biscuits',
      imageAsset: 'assets/images/chips.png',
    ),
    '2001200300165': InfosProduit(
      codeBarre: '2001200300165',
      nom: 'Soda orange 33 cl',
      marque: 'Fizz Atlas',
      categorie: 'Boissons',
      imageAsset: 'assets/images/soda_orange.png',
    ),
    '2001200300301': InfosProduit(
      codeBarre: '2001200300301',
      nom: 'Boisson énergisante 25 cl',
      marque: 'Fizz Atlas',
      categorie: 'Boissons',
      imageAsset: 'assets/images/boisson_energie.png',
    ),
    '2001200300172': InfosProduit(
      codeBarre: '2001200300172',
      nom: 'Cola 33 cl',
      marque: 'Fizz Atlas',
      categorie: 'Boissons',
      imageAsset: 'assets/images/soda_cola.png',
    ),
    '2001200300196': InfosProduit(
      codeBarre: '2001200300196',
      nom: 'Sardines à l\'huile',
      marque: 'Côte d\'Agadir',
      categorie: 'Conserves',
      imageAsset: 'assets/images/sardines.png',
    ),
    '2001200300318': InfosProduit(
      codeBarre: '2001200300318',
      nom: 'Concentré de tomate',
      marque: 'Côte d\'Agadir',
      categorie: 'Conserves',
      imageAsset: 'assets/images/concentre_tomate.png',
    ),
    '2001200300325': InfosProduit(
      codeBarre: '2001200300325',
      nom: 'Eau minérale 1,5 L',
      marque: 'Source Atlas',
      categorie: 'Boissons',
      imageAsset: 'assets/images/eau_minerale.png',
    ),
    '2001200300042': InfosProduit(
      codeBarre: '2001200300042',
      nom: 'Lait concentré sucré',
      marque: 'Oasis Doux',
      categorie: 'Conserves',
      imageAsset: 'assets/images/lait_concentre.png',
    ),
    '2001200300332': InfosProduit(
      codeBarre: '2001200300332',
      nom: 'Confiture de fraises',
      marque: 'Verger du Souss',
      categorie: 'Conserves',
      imageAsset: 'assets/images/confiture_fraise.png',
    ),
    '2001200300080': InfosProduit(
      codeBarre: '2001200300080',
      nom: 'Thon à l\'huile d\'olive',
      marque: 'Côte d\'Agadir',
      categorie: 'Conserves',
      imageAsset: 'assets/images/thon_conserve.png',
    ),
    '2001200300349': InfosProduit(
      codeBarre: '2001200300349',
      nom: 'Pois chiches',
      marque: 'Côte d\'Agadir',
      categorie: 'Conserves',
      imageAsset: 'assets/images/pois_chiches.png',
    ),
    '2001200300356': InfosProduit(
      codeBarre: '2001200300356',
      nom: 'Maïs doux',
      marque: 'Côte d\'Agadir',
      categorie: 'Conserves',
      imageAsset: 'assets/images/mais_doux.png',
    ),
  };

  // Jours restants avant la péremption (négatif = déjà expiré)
  // Répartition : expirés / 1 semaine / 1 mois / 2 mois / plus tard
  static const Map<String, int> _joursDemo = {
    '2001200300035': -1,
    '2001200300127': -2,
    '2001200300028': 0,
    '2001200300011': 0,
    '2001200300110': 1,
    '2001200300141': 1,
    '2001200300202': 4,
    '2001200300134': 5,
    '2001200300219': 6,
    '2001200300158': 7,
    '2001200300103': 9,
    '2001200300073': 12,
    '2001200300097': 14,
    '2001200300059': 16,
    '2001200300226': 18,
    '2001200300233': 20,
    '2001200300240': 22,
    '2001200300257': 25,
    '2001200300264': 28,
    '2001200300066': 33,
    '2001200300189': 35,
    '2001200300271': 38,
    '2001200300288': 40,
    '2001200300295': 42,
    '2001200300165': 45,
    '2001200300301': 48,
    '2001200300172': 52,
    '2001200300196': 55,
    '2001200300318': 58,
    '2001200300325': 120,
    '2001200300042': 150,
    '2001200300332': 180,
    '2001200300080': 200,
    '2001200300349': 240,
    '2001200300356': 260,
  };

  // Renvoie les infos du produit, ou null s'il n'est pas dans le catalogue
  static InfosProduit? chercher(String code) => _produits[code];

  // Produits pré-remplis dans le frigo (dates calculées à partir d'aujourd'hui)
  static List<Produit> produitsDemo() {
    final maintenant = DateTime.now();
    final aujourdhui = DateTime(maintenant.year, maintenant.month, maintenant.day);
    return _produits.values.map((infos) {
      final jours = _joursDemo[infos.codeBarre] ?? 7;
      return Produit(
        codeBarre: infos.codeBarre,
        nom: infos.nom,
        marque: infos.marque,
        categorie: infos.categorie,
        imageAsset: infos.imageAsset,
        datePeremption: aujourdhui.add(Duration(days: jours)),
      );
    }).toList();
  }
}
