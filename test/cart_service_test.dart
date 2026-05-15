import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:projet_myriam/services/cart_service.dart';

void main() {
  // Simule l'environnement de stockage local pour les tests
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CartService - Tests Unitaires', () {
    
    // Initialisation avant chaque test
    setUp(() async {
      // On repart d'un stockage vide à chaque fois
      SharedPreferences.setMockInitialValues({});
      await cartService.clearCart();
    });

    test('Le panier doit être initialement vide', () {
      // Vérifie que la liste 'cart' est vide au début
      expect(cartService.cart.isEmpty, true);
    });

    test('Ajouter un produit au panier', () async {
      const int productId = 42;
      await cartService.toggleCart(productId);
      
      // On vérifie que l'ID est bien présent dans la liste
      expect(cartService.cart.contains(productId), true);
      expect(cartService.isInCart(productId), true);
    });

    test('Vider le panier après un ajout', () async {
      // 1. On ajoute un produit
      await cartService.toggleCart(10);
      
      // 2. On vide tout
      await cartService.clearCart();
      
      // 3. On vérifie que c'est bien à 0
      expect(cartService.cart.length, 0);
    });

    test('Charger des favoris existants (Persistance)', () async {
      // On simule des données déjà écrites sur le disque
      SharedPreferences.setMockInitialValues({
        'cart': ['1', '2', '3']
      });

      // On demande au service de lire le stockage
      await cartService.loadCart();

      // On vérifie que les 3 éléments ont été récupérés et convertis en int
      expect(cartService.cart.length, 3);
      expect(cartService.cart, contains(2));
    });
  });
}