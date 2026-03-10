import 'package:shared_preferences/shared_preferences.dart';

class CartService {
  static const String key = "cart";
  List<int> cart = [];

  Future<void> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    cart = prefs.getStringList(key)?.map(int.parse).toList() ?? [];
  }

  Future<void> toggleCart(int id) async {
    final prefs = await SharedPreferences.getInstance();

    if (cart.contains(id)) {
      cart.remove(id);
    } else {
      cart.add(id);
    }

    prefs.setStringList(key, cart.map((e) => e.toString()).toList());
  }

  bool isInCart(int id) {
    return cart.contains(id);
  }

  Future<void> clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    cart.clear();
    prefs.setStringList(key, []);
  }
}

final cartService = CartService();
