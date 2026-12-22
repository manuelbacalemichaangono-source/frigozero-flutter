import 'package:flutter/material.dart';

// Petite pastille colorée : Expiré / Aujourd'hui / Demain / J-3…
class BadgePeremption extends StatelessWidget {
  final int jours; // jours restants avant la péremption

  const BadgePeremption({super.key, required this.jours});

  // Couleur forte associée à l'urgence (utilisée aussi pour la bordure des cartes)
  static Color couleur(int jours) {
    if (jours <= 1) return const Color(0xFFD9534F);  // rouge
    if (jours <= 7) return const Color(0xFFF0A23B);  // orange
    if (jours <= 30) return const Color(0xFFE3C33B); // jaune
    return const Color(0xFF4CAF7A);                  // vert
  }

  @override
  Widget build(BuildContext context) {
    final String libelle;
    if (jours < 0) {
      libelle = 'Expiré';
    } else if (jours == 0) {
      libelle = 'Aujourd\'hui';
    } else if (jours == 1) {
      libelle = 'Demain';
    } else {
      libelle = 'J-$jours';
    }
    final c = couleur(jours);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withOpacity(0.55)),
      ),
      child: Text(
        libelle,
        style: TextStyle(color: Color.lerp(c, Colors.black, 0.25), fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }
}
