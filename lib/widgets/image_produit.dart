import 'package:flutter/material.dart';
import '../outils/couleurs_app.dart';

// Affiche l'image d'un produit : image locale (assets), sinon image Internet, sinon une icône
class ImageProduit extends StatelessWidget {
  final String? imageUrl;
  final String? imageAsset;
  final double taille;
  final double rayon;

  const ImageProduit({
    super.key,
    this.imageUrl,
    this.imageAsset,
    this.taille = 46,
    this.rayon = 8,
  });

  @override
  Widget build(BuildContext context) {
    // Icône affichée si aucune image n'est disponible (ou si le fichier manque)
    final Widget remplacement = Container(
      width: taille,
      height: taille,
      color: CouleursApp.principaleClaire,
      child: Icon(Icons.inventory_2_outlined, color: CouleursApp.principale, size: taille * 0.5),
    );

    Widget image;
    if (imageAsset != null && imageAsset!.isNotEmpty) {
      image = Image.asset(
        imageAsset!,
        width: taille,
        height: taille,
        fit: BoxFit.contain,
        errorBuilder: (context, erreur, pile) => remplacement,
      );
    } else if (imageUrl != null && imageUrl!.isNotEmpty) {
      image = Image.network(
        imageUrl!,
        width: taille,
        height: taille,
        fit: BoxFit.contain,
        errorBuilder: (context, erreur, pile) => remplacement,
      );
    } else {
      image = remplacement;
    }

    // Cadre clair arrondi autour de l'image
    return Container(
      width: taille,
      height: taille,
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFD),
        borderRadius: BorderRadius.circular(rayon),
        border: Border.all(color: CouleursApp.bordure),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(rayon),
        child: image,
      ),
    );
  }
}
