import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../outils/couleurs_app.dart';
import '../providers/frigo_provider.dart';
import '../services/notification_service.dart';
import '../services/preferences_service.dart';

// Écran Réglages (ouvert avec l'icône ⚙ de l'AppBar)
class EcranReglages extends StatefulWidget {
  const EcranReglages({super.key});

  @override
  State<EcranReglages> createState() => _EcranReglagesState();
}

class _EcranReglagesState extends State<EcranReglages> {
  int _delai = 2;                                         // jours avant la péremption
  TimeOfDay _heure = const TimeOfDay(hour: 9, minute: 0); // heure des notifications
  bool _charge = false;

  @override
  void initState() {
    super.initState();
    _chargerReglages();
  }

  // Lecture des réglages enregistrés (SharedPreferences)
  Future<void> _chargerReglages() async {
    final delai = await PreferencesService.lireDelai();
    final heure = await PreferencesService.lireHeure();
    final minute = await PreferencesService.lireMinute();
    setState(() {
      _delai = delai;
      _heure = TimeOfDay(hour: heure, minute: minute);
      _charge = true;
    });
  }

  Future<void> _changerDelai(int jours) async {
    setState(() => _delai = jours);
    await PreferencesService.enregistrerDelai(jours);
    if (mounted) await context.read<FrigoProvider>().reprogrammerNotifications();
  }

  Future<void> _choisirHeure() async {
    final TimeOfDay? choix = await showTimePicker(context: context, initialTime: _heure);
    if (choix == null) return;
    setState(() => _heure = choix);
    await PreferencesService.enregistrerHeure(choix.hour, choix.minute);
    if (mounted) await context.read<FrigoProvider>().reprogrammerNotifications();
  }

  Future<void> _modeDemo() async {
    final produits = context.read<FrigoProvider>().produits;
    NotificationService.demo(produits.isNotEmpty ? produits.first : null);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Une notification arrivera dans 30 secondes')),
    );
  }

  Future<void> _chargerDemo() async {
    final ajoutes = await context.read<FrigoProvider>().chargerDemo();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$ajoutes produits de démonstration remis dans le frigo')),
    );
  }

  Future<void> _effacerTout() async {
    final bool? confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Effacer toutes les données ?'),
        content: const Text('Tous les produits du frigo seront supprimés.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Effacer', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirme == true && mounted) {
      await context.read<FrigoProvider>().toutEffacer();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Toutes les données ont été effacées')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final heureTexte =
        '${_heure.hour.toString().padLeft(2, '0')}:${_heure.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text('Réglages', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: !_charge
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // ---------- Délai d'alerte ----------
                const Text('Me prévenir avant la péremption',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [1, 2, 3, 7].map((j) {
                    final selectionne = j == _delai;
                    return ChoiceChip(
                      label: Text(j == 7 ? '1 semaine' : '$j jour${j > 1 ? 's' : ''}'),
                      selected: selectionne,
                      showCheckmark: false,
                      selectedColor: CouleursApp.principale,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(color: selectionne ? Colors.white : CouleursApp.texte),
                      onSelected: (_) => _changerDelai(j),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // ---------- Heure ----------
                _carte(
                  ListTile(
                    leading: const Icon(Icons.access_time, color: CouleursApp.principale),
                    title: const Text('Heure des notifications'),
                    trailing: Text(heureTexte,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    onTap: _choisirHeure,
                  ),
                ),

                // ---------- Mode démo ----------
                _carte(
                  ListTile(
                    leading: const Icon(Icons.notifications_active_outlined, color: CouleursApp.principale),
                    title: const Text('Mode démo'),
                    subtitle: const Text('Recevoir une notification dans 30 secondes'),
                    onTap: _modeDemo,
                  ),
                ),

                // ---------- Produits de démonstration ----------
                _carte(
                  ListTile(
                    leading: const Icon(Icons.inventory_2_outlined, color: CouleursApp.principale),
                    title: const Text('Produits de démonstration'),
                    subtitle: const Text('Remettre les produits d\'exemple avec des dates à jour'),
                    onTap: _chargerDemo,
                  ),
                ),

                // ---------- Effacer ----------
                _carte(
                  ListTile(
                    leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    title: const Text('Effacer toutes les données',
                        style: TextStyle(color: Colors.redAccent)),
                    onTap: _effacerTout,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _carte(Widget enfant) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: CouleursApp.bordure),
      ),
      child: enfant,
    );
  }
}
