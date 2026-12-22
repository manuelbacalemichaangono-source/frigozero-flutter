import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../modeles/produit.dart';

// Persistance des données locales : base SQLite enregistrée sur le téléphone
class BaseLocale {
  static Database? _base;

  // Ouvre la base une seule fois (équivalent de SQLiteOpenHelper du cours)
  static Future<Database> get base async {
    _base ??= await _ouvrir();
    return _base!;
  }

  static Future<Database> _ouvrir() async {
    final chemin = join(await getDatabasesPath(), 'frigozero.db');
    return openDatabase(
      chemin,
      version: 1,
      onCreate: (db, version) async {
        // 1re ouverture : création de la table
        await db.execute('''
          CREATE TABLE produits(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            code_barre TEXT,
            nom TEXT NOT NULL,
            marque TEXT,
            categorie TEXT,
            image_url TEXT,
            image_asset TEXT,
            date_peremption TEXT NOT NULL,
            prix REAL
          )
        ''');
      },
    );
  }

  // INSERT : renvoie l'id créé
  static Future<int> inserer(Produit p) async {
    final db = await base;
    return db.insert('produits', p.toMap());
  }

  // SELECT : tous les produits triés par date de péremption
  static Future<List<Produit>> lireTous() async {
    final db = await base;
    final lignes = await db.query('produits', orderBy: 'date_peremption ASC');
    return lignes.map((ligne) => Produit.fromMap(ligne)).toList();
  }

  // UPDATE
  static Future<void> modifier(Produit p) async {
    final db = await base;
    await db.update('produits', p.toMap(), where: 'id = ?', whereArgs: [p.id]);
  }

  // DELETE d'un produit
  static Future<void> supprimer(int id) async {
    final db = await base;
    await db.delete('produits', where: 'id = ?', whereArgs: [id]);
  }

  // DELETE de tous les produits
  static Future<void> toutEffacer() async {
    final db = await base;
    await db.delete('produits');
  }
}