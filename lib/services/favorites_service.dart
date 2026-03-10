import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService {
  static const String key = "favorites";
  List<int> favorites = [];

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    favorites = prefs.getStringList(key)?.map(int.parse).toList() ?? [];
  }

  Future<void> toggleFavorite(int id) async {
    final prefs = await SharedPreferences.getInstance();

    if (favorites.contains(id)) {
      favorites.remove(id);
    } else {
      favorites.add(id);
    }

    prefs.setStringList(key, favorites.map((e) => e.toString()).toList());
  }

  bool isFavorite(int id) {
    return favorites.contains(id);
  }
}

final favoritesService = FavoritesService();
