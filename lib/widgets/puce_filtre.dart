import 'package:flutter/material.dart';
import '../outils/couleurs_app.dart';

// Puce arrondie sélectionnable (périodes de l'Accueil, catégories de Mon frigo)
class PuceFiltre extends StatelessWidget {
  final String libelle;
  final bool selectionnee;
  final VoidCallback onTap;
  final int? nombre; // petit compteur dans une bulle (facultatif)

  const PuceFiltre({
    super.key,
    required this.libelle,
    required this.selectionnee,
    required this.onTap,
    this.nombre,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          gradient: selectionnee
              ? const LinearGradient(colors: [CouleursApp.principale, Color(0xFF8FB8E3)])
              : null,
          color: selectionnee ? null : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selectionnee ? CouleursApp.principale : CouleursApp.bordure,
            width: 1.4,
          ),
          boxShadow: selectionnee
              ? [BoxShadow(color: CouleursApp.principale.withOpacity(0.30), blurRadius: 8, offset: const Offset(0, 3))]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              libelle,
              style: TextStyle(
                color: selectionnee ? Colors.white : CouleursApp.texte,
                fontWeight: selectionnee ? FontWeight.w700 : FontWeight.w500,
                fontSize: 13.5,
              ),
            ),
            if (nombre != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: selectionnee ? Colors.white : CouleursApp.principaleClaire,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$nombre',
                  style: const TextStyle(
                    color: CouleursApp.principale,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
