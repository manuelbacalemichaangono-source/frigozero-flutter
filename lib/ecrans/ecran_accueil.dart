import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../modeles/produit.dart';
import '../outils/couleurs_app.dart';
import '../providers/frigo_provider.dart';
import '../widgets/carte_produit.dart';
import '../widgets/puce_filtre.dart';
import 'ecran_detail_produit.dart';

// Une période de l'Accueil : intervalle de jours [min ; max]
class _Periode {
  final String libelle;
  final int min;
  final int max;
  const _Periode(this.libelle, this.min, this.max);
}

// Onglet 1 : les produits qui expirent dans chaque période
class EcranAccueil extends StatefulWidget {
  const EcranAccueil({super.key});

  @override
  State<EcranAccueil> createState() => _EcranAccueilState();
}

class _EcranAccueilState extends State<EcranAccueil> {
  // Périodes sans chevauchement : chaque produit n'apparaît que dans une seule
  static const List<_Periode> _periodes = [
    _Periode('1 semaine', 0, 7),
    _Periode('1 mois', 8, 30),
    _Periode('2 mois', 31, 60),
  ];

  int _choix = 0;            // index de la période sélectionnée
  bool _voirExpires = false; // true quand on appuie sur le bandeau rouge
  final ScrollController _defilement = ScrollController(); // pour la barre de défilement

  @override
  void dispose() {
    _defilement.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final frigo = context.watch<FrigoProvider>(); // se reconstruit à chaque changement

    if (frigo.chargement) {
      return const Center(child: CircularProgressIndicator());
    }

    final periode = _periodes[_choix];
    final List<Produit> expires = frigo.expires;
    final List<Produit> liste =
        _voirExpires ? expires : frigo.expirantEntre(periode.min, periode.max);

    return Scrollbar(
      controller: _defilement,
      thumbVisibility: true, // barre toujours visible
      thickness: 6,
      radius: const Radius.circular(8),
      child: ListView(
      controller: _defilement,
      padding: const EdgeInsets.fromLTRB(16, 16, 20, 24),
      children: [
        // ---------- Puces des périodes ----------
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: List.generate(_periodes.length, (i) {
            final p = _periodes[i];
            return PuceFiltre(
              libelle: p.libelle,
              nombre: frigo.expirantEntre(p.min, p.max).length,
              selectionnee: !_voirExpires && i == _choix,
              onTap: () => setState(() {
                _choix = i;
                _voirExpires = false;
              }),
            );
          }),
        ),
        const SizedBox(height: 16),

        // ---------- Grand chiffre ----------
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _voirExpires
                  ? const [Color(0xFFD9534F), Color(0xFFEE8A86)]
                  : const [CouleursApp.principale, Color(0xFF9CC2EA)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: (_voirExpires ? const Color(0xFFD9534F) : CouleursApp.principale).withOpacity(0.25),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.22),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withOpacity(0.6), width: 2),
                ),
                child: Text(
                  '${liste.length}',
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  _voirExpires ? 'Déjà expirés' : 'D\'ici ${periode.libelle}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
                ),
              ),
              Icon(
                _voirExpires ? Icons.warning_amber_rounded : Icons.schedule,
                color: Colors.white,
                size: 30,
              ),
            ],
          ),
        ),

        // ---------- Bandeau des produits expirés (cliquable) ----------
        if (expires.isNotEmpty && !_voirExpires) ...[
          const SizedBox(height: 12),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _voirExpires = true),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFDECEC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFF2B8B5)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Color(0xFFC0443F)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${expires.length} expiré${expires.length > 1 ? 's' : ''}',
                      style: const TextStyle(color: Color(0xFFC0443F), fontWeight: FontWeight.w700),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Color(0xFFC0443F)),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),

        // ---------- Produits de la période ----------
        if (liste.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 40),
            child: Icon(Icons.check_circle_outline, size: 64, color: CouleursApp.principale),
          )
        else
          ...liste.map(
            (p) => CarteProduit(
              produit: p,
              dateLongue: true,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => EcranDetailProduit(produit: p)),
              ),
            ),
          ),
      ],
      ),
    );
  }
}
