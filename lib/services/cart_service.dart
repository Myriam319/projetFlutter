import 'package:shared_preferences/shared_preferences.dart';

/// Service gérant la logique du panier d'achat et sa sauvegarde locale.
class CartService {
  // Liste d'IDs de produits stockés en mémoire vive (RAM)
  List<int> cart = [];

  CartService();

  /// Charge le panier depuis le stockage physique du téléphone.
  /// À appeler au démarrage de l'application.
  Future<void> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Récupère la liste de chaînes (StringList), 
    // puis convertit chaque String en entier (int) pour remplir notre liste 'cart'.
    // Si la liste n'existe pas encore, on initialise avec une liste vide [].
    cart = prefs.getStringList('cart')?.map(int.parse).toList() ?? [];
  }

  /// Sauvegarde l'état actuel de la liste 'cart' dans le stockage local.
  Future<void> saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    
    // SharedPreferences ne stocke pas les entiers en liste, 
    // on doit donc re-convertir nos IDs (int) en chaînes de caractères (String).
    prefs.setStringList('cart', cart.map((e) => e.toString()).toList());
  }

  /// Vérifie si un produit spécifique est déjà présent dans le panier.
  bool isInCart(int id) => cart.contains(id);

  /// Ajoute ou retire un produit du panier (bascule).
  /// Utile pour un bouton "Ajouter au panier / Retirer".
  Future<void> toggleCart(int id) async {
    if (isInCart(id)) {
      cart.remove(id); // Retire si présent
    } else {
      cart.add(id);    // Ajoute si absent
    }
    // Très important : on sauvegarde après chaque modification 
    // pour ne pas perdre les données si l'utilisateur quitte l'app.
    await saveCart();
  }

  /// Vide complètement le panier.
  Future<void> clearCart() async {
    cart.clear();    // Vide la liste en mémoire
    await saveCart(); // Met à jour le stockage local
  }
}

// Création d'une instance unique accessible partout dans l'application.
final cartService = CartService();

