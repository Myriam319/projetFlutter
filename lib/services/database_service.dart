// services/database_service.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  _initDb() async {
    String path = join(await getDatabasesPath(), 'history.db');
    return await openDatabase(path, version: 1, onCreate: (db, version) {
      // Création de la table historique
      return db.execute(
        "CREATE TABLE orders(id INTEGER PRIMARY KEY AUTOINCREMENT, date TEXT, items TEXT, total REAL)"
      );
    });
  }

  /// Sauvegarde une commande dans SQLite
  Future<void> saveOrder(List<dynamic> products) async {
    final dbClient = await db;
    
    // Calcul du total basé sur le prix des produits[cite: 2, 10]
    double total = products.fold(0.0, (sum, item) => sum + (item['price'] as num).toDouble());
    
    // On transforme la liste des titres en une seule chaîne de caractères pour le résumé
    String itemsSummary = products.map((p) => p['title']).join(', ');

    await dbClient.insert('orders', {
      'date': DateTime.now().toIso8601String(),
      'items': itemsSummary,
      'total': total,
    });
  }

  /// ⭐ NOUVEAU : Récupère l'historique complet
  /// Trié du plus récent au plus ancien (id DESC)
  Future<List<Map<String, dynamic>>> getOrderHistory() async {
    final dbClient = await db;
    // Retourne une liste de Maps représentant chaque ligne de la table
    return await dbClient.query('orders', orderBy: "id DESC");
  }

  /// ⭐ OPTIONNEL : Supprimer une commande spécifique
  Future<void> deleteOrder(int id) async {
    final dbClient = await db;
    await dbClient.delete(
      'orders',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// ⭐ OPTIONNEL : Vider tout l'historique
  Future<void> clearHistory() async {
    final dbClient = await db;
    await dbClient.delete('orders');
  }
}

final databaseService = DatabaseService();