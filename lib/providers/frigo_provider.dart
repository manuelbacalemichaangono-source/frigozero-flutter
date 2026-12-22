import 'package:flutter/foundation.dart';
import '../modeles/produit.dart';
import '../services/base_locale.dart';
import '../services/catalogue_local.dart';
import '../services/notification_service.dart';
import '../services/preferences_service.dart';

// Gestion de l'état avancée : la liste des produits est centralisée ici
// et partagée par tous les écrans (Accueil, Mon frigo, Scanner, Détail…)
class FrigoProvider extends ChangeNotifier {
  List<Produit> _produits = [];
  bool _chargement = true;

  List<Produit> get produits => List.unmodifiable(_produits); // triés par date
  bool get chargement => _chargement;

  // Produits qui expirent dans un intervalle de jours [min ; max]
  // ex. (0, 7) = d'ici 1 semaine, (8, 30) = d'ici 1 mois, (31, 60) = d'ici 2 mois
  List<Produit> expirantEntre(int min, int max) => _produits
      .where((p) => p.joursRestants >= min && p.joursRestants <= max)
      .toList();

  // Produits dont la date est dépassée
  List<Produit> get expires => _produits.where((p) => p.joursRestants < 0).toList();

  Produit? parId(int? id) {
    if (id == null) return null;
    for (final p in _produits) {
      if (p.id == id) return p;
    }
    return null;
  }

  // Lecture de SQLite au démarrage de l'application
  Future<void> charger() async {
    _produits = await BaseLocale.lireTous();

    // Produits de démonstration : installés (ou mis à jour) si la version a changé
    final version = await PreferencesService.lireVersionDemo();
    if (version < CatalogueLocal.versionDemo) {
      await _reinitialiserDemo();
      await PreferencesService.enregistrerVersionDemo(CatalogueLocal.versionDemo);
    }

    _trier();
    _chargement = false;
    notifyListeners();
  }

  Future<void> ajouter(Produit p) async {
    final id = await BaseLocale.inserer(p);  // 1) SQLite
    final nouveau = p.copyWith(id: id);
    _produits.add(nouveau);                  // 2) état en mémoire
    _trier();
    notifyListeners();                       // 3) tous les écrans se mettent à jour
    await _programmerNotification(nouveau);  // 4) rappel avant péremption
  }

  Future<void> retirer(Produit p) async {
    if (p.id == null) return;
    await BaseLocale.supprimer(p.id!);
    await NotificationService.annuler(p.id!);
    _produits.removeWhere((e) => e.id == p.id);
    notifyListeners();
  }

  Future<void> modifierPrix(Produit p, double prix) async {
    final modifie = p.copyWith(prix: prix);
    await BaseLocale.modifier(modifie);
    final index = _produits.indexWhere((e) => e.id == p.id);
    if (index != -1) _produits[index] = modifie;
    notifyListeners();
  }

  Future<void> toutEffacer() async {
    await BaseLocale.toutEffacer();
    await NotificationService.toutAnnuler();
    _produits.clear();
    notifyListeners();
  }

  // Bouton des réglages : remet les produits de démo avec des dates à jour
  Future<int> chargerDemo() async {
    final nombre = await _reinitialiserDemo();
    _trier();
    notifyListeners();
    return nombre;
  }

  // Supprime les anciens produits de démo puis les ajoute de nouveau
  Future<int> _reinitialiserDemo() async {
    final anciens = _produits.where((p) => CatalogueLocal.chercher(p.codeBarre) != null).toList();
    for (final p in anciens) {
      if (p.id != null) {
        await BaseLocale.supprimer(p.id!);
        await NotificationService.annuler(p.id!);
      }
      _produits.remove(p);
    }

    final demo = CatalogueLocal.produitsDemo();
    for (final p in demo) {
      final id = await BaseLocale.inserer(p);
      final nouveau = p.copyWith(id: id);
      _produits.add(nouveau);
      await _programmerNotification(nouveau);
    }
    return demo.length;
  }

  // Appelée quand on change le délai ou l'heure dans les réglages
  Future<void> reprogrammerNotifications() async {
    await NotificationService.toutAnnuler();
    for (final p in _produits) {
      await _programmerNotification(p);
    }
  }

  Future<void> _programmerNotification(Produit p) async {
    try {
      final delai = await PreferencesService.lireDelai();
      final heure = await PreferencesService.lireHeure();
      final minute = await PreferencesService.lireMinute();
      await NotificationService.programmer(p, delaiJours: delai, heure: heure, minute: minute);
    } catch (e) {
      debugPrint('Notification non programmée : $e'); // l'appli continue de fonctionner
    }
  }

  void _trier() => _produits.sort((a, b) => a.datePeremption.compareTo(b.datePeremption));
}
