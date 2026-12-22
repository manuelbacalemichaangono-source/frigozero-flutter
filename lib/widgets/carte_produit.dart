import 'package:flutter/material.dart';
import '../modeles/produit.dart';
import '../outils/couleurs_app.dart';
import '../outils/outils_dates.dart';
import 'badge_peremption.dart';
import 'image_produit.dart';

// Carte d'un produit (utilisée dans Accueil et Mon frigo)
class CarteProduit extends StatelessWidget {
  final Produit produit;
  final VoidCallback onTap;
  final bool dateLongue; // true : « Vendredi 25 décembre 2026 », false : « 25/12/2026 »

  const CarteProduit({
    super.key,
    required this.produit,
    required this.onTap,
    this.dateLongue = false,
  });

  @override
  Widget build(BuildContext context) {
    final date = dateLongue
        ? OutilsDates.longue(produit.datePeremption)
        : OutilsDates.courte(produit.datePeremption);
    final couleurUrgence = BadgePeremption.couleur(produit.joursRestants);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: CouleursApp.bordure),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // bande colorée selon l'urgence
                Container(
                  width: 6,
                  decoration: BoxDecoration(
                    color: couleurUrgence,
                    borderRadius: const BorderRadius.horizontal(left: Radius.circular(14)),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
                    child: Row(
                      children: [
                        ImageProduit(
                          imageUrl: produit.imageUrl,
                          imageAsset: produit.imageAsset,
                          taille: 54,
                          rayon: 10,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                produit.nom,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 15, color: CouleursApp.texte),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.event, size: 14, color: CouleursApp.texteSecondaire),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      date,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12, color: CouleursApp.texteSecondaire),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        BadgePeremption(jours: produit.joursRestants),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
