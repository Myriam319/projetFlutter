import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService {
  List<int> favorites = [];

  FavoritesService();

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    favorites = prefs.getStringList('favorites')?.map(int.parse).toList() ?? [];
  }

  Future<void> saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setStringList('favorites', favorites.map((e) => e.toString()).toList());
  }

  bool isFavorite(int id) => favorites.contains(id);

  Future<void> toggleFavorite(int id) async {
    if (isFavorite(id)) {
      favorites.remove(id);
    } else {
      favorites.add(id);
    }
    await saveFavorites();
  }
}

final favoritesService = FavoritesService();
