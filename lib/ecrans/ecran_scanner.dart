import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../modeles/infos_produit.dart';
import '../modeles/produit.dart';
import '../outils/couleurs_app.dart';
import '../outils/outils_dates.dart';
import '../providers/frigo_provider.dart';
import '../services/api_service.dart';
import '../services/catalogue_local.dart';
import '../widgets/image_produit.dart';

// Onglet 3 : lire un code-barres (caméra, galerie ou saisie) puis ajouter le produit au frigo
class EcranScanner extends StatefulWidget {
  const EcranScanner({super.key});

  @override
  State<EcranScanner> createState() => _EcranScannerState();
}

// WidgetsBindingObserver : arrêter / relancer la caméra quand l'application passe en arrière-plan
class _EcranScannerState extends State<EcranScanner> with WidgetsBindingObserver {
  // Fonctionnalité native : caméra (lecture des codes-barres EAN)
  final MobileScannerController _camera = MobileScannerController(
    autoStart: false, // on démarre la caméra nous-mêmes (voir _demarrerCamera)
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.ean13, BarcodeFormat.ean8, BarcodeFormat.upcA],
  );

  bool _codeEnCours = false;  // un code est déjà en traitement : on ignore les suivants
  bool _recherche = false;    // recherche du produit en cours (API)
  String? _code;              // code-barres lu
  InfosProduit? _infos;       // infos trouvées (catalogue local ou Open Food Facts)
  DateTime? _date;            // date de péremption choisie

  // Champs du formulaire (pré-remplis si le produit est trouvé)
  final _nom = TextEditingController();
  final _marque = TextEditingController();
  final _prix = TextEditingController();
  String _categorie = 'Autres';
  final ScrollController _defilement = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _demarrerCamera(); // demande l'autorisation puis allume la caméra
  }

  // Démarre la caméra (la fenêtre d'autorisation s'affiche la 1re fois)
  Future<void> _demarrerCamera() async {
    try {
      await _camera.start();
    } catch (e) {
      debugPrint('Caméra indisponible : $e');
    }
  }

  // Application en arrière-plan : on coupe la caméra ; au retour : on la relance
  @override
  void didChangeAppLifecycleState(AppLifecycleState etat) {
    if (etat == AppLifecycleState.resumed) {
      _demarrerCamera();
    } else if (etat == AppLifecycleState.inactive || etat == AppLifecycleState.paused) {
      _camera.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _defilement.dispose();
    _camera.dispose();
    _nom.dispose();
    _marque.dispose();
    _prix.dispose();
    super.dispose();
  }

  // ---------- 1) Un code a été lu : on cherche le produit ----------
  Future<void> _traiterCode(String code) async {
    if (_codeEnCours) return;
    setState(() {
      _codeEnCours = true;
      _recherche = true;
      _code = code;
      _infos = null;
    });

    // a) catalogue local (nos produits de démonstration)  b) sinon API Open Food Facts
    InfosProduit? infos = CatalogueLocal.chercher(code);
    if (infos == null) {
      try {
        infos = await ApiService.chercherProduit(code);
      } catch (e) {
        infos = null; // pas de réseau : on passera en saisie manuelle
      }
    }

    if (!mounted) return;
    setState(() {
      _recherche = false;
      _infos = infos;
      _date = DateTime.now().add(const Duration(days: 7)); // valeur proposée
      _nom.text = infos?.nom ?? '';
      _marque.text = infos?.marque ?? '';
      _categorie = infos?.categorie ?? 'Autres';
      _prix.clear();
    });
  }

  // ---------- 2) Lire le code depuis une image de la galerie ----------
  Future<void> _depuisGalerie() async {
    final XFile? image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image == null) return; // l'utilisateur a annulé

    final BarcodeCapture? capture = await _camera.analyzeImage(image.path);
    final String? code = (capture != null && capture.barcodes.isNotEmpty)
        ? capture.barcodes.first.rawValue
        : null;

    if (!mounted) return;
    if (code == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aucun code-barres trouvé sur cette image')),
      );
    } else {
      _traiterCode(code);
    }
  }

  // ---------- 3) Saisir le code à la main ----------
  Future<void> _saisieManuelle() async {
    final controleur = TextEditingController();
    final String? code = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Saisir le code-barres'),
        content: TextField(
          controller: controleur,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Ex. 2001200300011'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          TextButton(
            onPressed: () => Navigator.pop(context, controleur.text.trim()),
            child: const Text('Valider'),
          ),
        ],
      ),
    );
    if (code != null && code.isNotEmpty) _traiterCode(code);
  }

  // ---------- Choisir la date de péremption ----------
  Future<void> _choisirDate() async {
    final maintenant = DateTime.now();
    final DateTime? choix = await showDatePicker(
      context: context,
      initialDate: _date ?? maintenant,
      firstDate: maintenant.subtract(const Duration(days: 30)),
      lastDate: maintenant.add(const Duration(days: 365 * 3)),
      helpText: 'Date de péremption',
    );
    if (choix != null) setState(() => _date = choix);
  }

  // ---------- Enregistrer dans le frigo ----------
  Future<void> _ajouterAuFrigo() async {
    if (_nom.text.trim().isEmpty || _date == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Indiquez au moins le nom et la date de péremption')),
      );
      return;
    }

    final produit = Produit(
      codeBarre: _code ?? '',
      nom: _nom.text.trim(),
      marque: _marque.text.trim(),
      categorie: _categorie,
      imageUrl: _infos?.imageUrl,
      imageAsset: _infos?.imageAsset,
      datePeremption: _date!,
      prix: double.tryParse(_prix.text.replaceAll(',', '.')),
    );

    await context.read<FrigoProvider>().ajouter(produit); // Provider -> SQLite -> notification
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('« ${produit.nom} » ajouté au frigo ✅')),
    );
    _recommencer();
  }

  void _recommencer() {
    setState(() {
      _codeEnCours = false;
      _code = null;
      _infos = null;
      _date = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      controller: _defilement,
      thumbVisibility: true, // barre toujours visible
      thickness: 6,
      radius: const Radius.circular(8),
      child: ListView(
      controller: _defilement,
      padding: const EdgeInsets.fromLTRB(16, 16, 20, 24),
      children: [
        // ---------- Zone caméra ----------
        Container(
          height: 230,
          decoration: BoxDecoration(
            color: const Color(0xFF1E2A36), // fond sombre visible même sans caméra
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: CouleursApp.principale, width: 2),
            boxShadow: [
              BoxShadow(color: CouleursApp.principale.withOpacity(0.25), blurRadius: 12, offset: const Offset(0, 5)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              alignment: Alignment.center,
              children: [
                MobileScanner(
                  controller: _camera,
                  onDetect: (BarcodeCapture capture) {
                    if (capture.barcodes.isEmpty) return;
                    final code = capture.barcodes.first.rawValue;
                    if (code != null) _traiterCode(code);
                  },
                  // affiché si la caméra ne démarre pas (émulateur sans caméra, permission refusée…)
                  errorBuilder: (context, erreur, enfant) => const Center(
                    child: Icon(Icons.no_photography_outlined, color: Colors.white54, size: 56),
                  ),
                ),
                // cadre de visée
                Container(
                  width: 240,
                  height: 120,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 2.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                // ligne rouge du laser
                Container(width: 210, height: 2, color: const Color(0xFFFF6B6B)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // ---------- Galerie / Saisie ----------
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Galerie'),
                style: _styleBoutonContour(),
                onPressed: _depuisGalerie,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.keyboard_outlined),
                label: const Text('Saisir le code'),
                style: _styleBoutonContour(),
                onPressed: _saisieManuelle,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // ---------- Résultat ----------
        if (_recherche)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_code != null)
          _carteResultat(),
      ],
      ),
    );
  }

  // Carte affichée après la lecture d'un code
  Widget _carteResultat() {
    final trouve = _infos != null;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: CouleursApp.bordure),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // En-tête : image + infos
          Row(
            children: [
              ImageProduit(imageUrl: _infos?.imageUrl, imageAsset: _infos?.imageAsset, taille: 56, rayon: 6),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trouve ? _infos!.nom : 'Produit introuvable',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    Text(
                      trouve ? 'Complétez la date de péremption' : 'Saisissez ses informations',
                      style: const TextStyle(fontSize: 12, color: CouleursApp.texteSecondaire),
                    ),
                    Text('Code : $_code',
                        style: const TextStyle(fontSize: 12, color: CouleursApp.texteSecondaire)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Champs (modifiables)
          TextField(controller: _nom, decoration: _deco('Nom du produit')),
          const SizedBox(height: 10),
          TextField(controller: _marque, decoration: _deco('Marque')),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: _categorie,
            decoration: _deco('Catégorie'),
            items: Produit.categories
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) => setState(() => _categorie = v ?? 'Autres'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _prix,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: _deco('Prix en DH (facultatif)'),
          ),
          const SizedBox(height: 12),

          // Date de péremption
          const Text('Date de péremption', style: TextStyle(color: CouleursApp.texteSecondaire)),
          const SizedBox(height: 6),
          InkWell(
            onTap: _choisirDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: CouleursApp.fond,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: CouleursApp.bordure),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, size: 18, color: CouleursApp.principale),
                  const SizedBox(width: 10),
                  Text(_date == null ? 'Choisir une date' : OutilsDates.courte(_date!),
                      style: const TextStyle(fontSize: 15)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Raccourcis rapides
          Wrap(
            spacing: 8,
            children: [
              _raccourci('+3 j', 3),
              _raccourci('+7 j', 7),
              _raccourci('+1 mois', 30),
            ],
          ),
          const SizedBox(height: 14),

          SizedBox(
            height: 46,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: CouleursApp.principale,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: _ajouterAuFrigo,
              child: const Text('Ajouter au frigo', style: TextStyle(fontSize: 15)),
            ),
          ),
          TextButton(onPressed: _recommencer, child: const Text('Scanner un autre produit')),
        ],
      ),
    );
  }

  Widget _raccourci(String texte, int jours) {
    return ActionChip(
      label: Text(texte),
      backgroundColor: CouleursApp.principaleClaire,
      side: BorderSide.none,
      labelStyle: const TextStyle(color: CouleursApp.principale, fontWeight: FontWeight.w600),
      onPressed: () => setState(() => _date = DateTime.now().add(Duration(days: jours))),
    );
  }

  InputDecoration _deco(String libelle) {
    return InputDecoration(
      labelText: libelle,
      isDense: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  ButtonStyle _styleBoutonContour() {
    return OutlinedButton.styleFrom(
      foregroundColor: CouleursApp.principale,
      side: const BorderSide(color: CouleursApp.principale, width: 1.5),
      backgroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );
  }
}
