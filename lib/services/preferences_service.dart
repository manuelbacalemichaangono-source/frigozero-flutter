import 'package:shared_preferences/shared_preferences.dart';

// Persistance locale (clé-valeur) : les réglages de l'utilisateur
class PreferencesService {
  static const String _cleDelai = 'delai_alerte';
  static const String _cleHeure = 'heure_notification';
  static const String _cleMinute = 'minute_notification';
  static const String _cleVersionDemo = 'version_demo';

  // Délai d'alerte en jours (2 par défaut)
  static Future<int> lireDelai() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_cleDelai) ?? 2;
  }

  static Future<void> enregistrerDelai(int jours) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_cleDelai, jours);
  }

  // Heure des notifications (9 h 00 par défaut)
  static Future<int> lireHeure() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_cleHeure) ?? 9;
  }

  static Future<int> lireMinute() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_cleMinute) ?? 0;
  }

  static Future<void> enregistrerHeure(int heure, int minute) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_cleHeure, heure);
    await prefs.setInt(_cleMinute, minute);
  }

  // Version des produits de démonstration déjà installée (0 = aucune)
  static Future<int> lireVersionDemo() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_cleVersionDemo) ?? 0;
  }

  static Future<void> enregistrerVersionDemo(int version) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_cleVersionDemo, version);
  }
}
