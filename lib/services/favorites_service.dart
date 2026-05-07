import 'package:shared_preferences/shared_preferences.dart';
// Permet de stocker des données localement sur l'appareil (clé/valeur)

class FavoritesService {
  // Liste contenant les IDs des produits ajoutés en favoris
  List<int> favorites = [];

  FavoritesService(); // Constructeur vide

  // Charge les favoris enregistrés dans la mémoire du téléphone
  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance(); 
    // Récupère l'accès au stockage local

    favorites = prefs.getStringList('favorites')
        ?.map(int.parse) // Convertit chaque string en int
        .toList() 
        ?? []; // Si rien n'est stocké → liste vide
  }

  // Sauvegarde la liste des favoris dans le stockage local
  Future<void> saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    // SharedPreferences ne stocke pas les int, donc on convertit en String
    prefs.setStringList(
      'favorites',
      favorites.map((e) => e.toString()).toList(),
    );
  }

  // Vérifie si un produit est dans les favoris
  bool isFavorite(int id) => favorites.contains(id);

  // Ajoute ou retire un produit des favoris
  Future<void> toggleFavorite(int id) async {
    if (isFavorite(id)) {
      favorites.remove(id); // Si déjà favori → on retire
    } else {
      favorites.add(id); // Sinon → on ajoute
    }

    await saveFavorites(); // On sauvegarde la nouvelle liste
  }
}

// Instance globale du service, accessible partout dans l'app
final favoritesService = FavoritesService();

