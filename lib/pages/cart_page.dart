import 'package:flutter/material.dart';
import '../services/cart_service.dart';
import '../services/product_service.dart';
import '../services/supabase_order_service.dart'; // Nouvel import pour Supabase
import 'product_detail_page.dart';

class CartPage extends StatefulWidget {
  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  Future<void>? _loadFuture;

  @override
  void initState() {
    super.initState();
    // Chargement initial du panier depuis le stockage local[cite: 1, 8]
    _loadFuture = cartService.loadCart();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mon panier"),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () async {
              // Vide le panier local sans passer par Supabase[cite: 1, 8]
              await cartService.clearCart();
              setState(() {});
            },
          )
        ],
      ),
      body: FutureBuilder(
        future: Future.wait([
          ProductService().fetchProducts(),
          _loadFuture!,
        ]),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final products = snapshot.data![0] as List;
          final cartIds = cartService.cart;
          final cartProducts =
              products.where((p) => cartIds.contains(p["id"])).toList();

          if (cartProducts.isEmpty) {
            return const Center(child: Text("Votre panier est vide"));
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: cartProducts.length,
                  itemBuilder: (context, index) {
                    final product = cartProducts[index];

                    return ListTile(
                      leading: Image.network(product["images"][0]),
                      title: Text(product["title"]),
                      subtitle: Text("${product["price"]} €"),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ProductDetailPage(product: product),
                          ),
                        ).then((_) => setState(() {}));
                      },
                    );
                  },
                ),
              ),

              // BOUTON VALIDER (Sauvegarde sur Supabase)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: Colors.green,
                  ),
                  onPressed: () async {
                    try {
                      // 1. Sauvegarde l'historique dans Supabase via le service
                      await orderService.saveOrderToSupabase(cartProducts);
                      
                      // 2. Affiche le message de succès si la sauvegarde a réussi
                      if (!mounted) return;
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text("Commande validée"),
                          content: const Text("Votre historique a été sauvegardé sur Supabase !"),
                          actions: [
                            TextButton(
                              onPressed: () async {
                                Navigator.pop(context);
                                // 3. On vide le panier localement seulement après confirmation[cite: 1, 8]
                                await cartService.clearCart();
                                setState(() {});
                              },
                              child: const Text("OK"),
                            )
                          ],
                        ),
                      );
                    } catch (e) {
                      // Gestion des erreurs (ex: problème de connexion Supabase)
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Erreur de sauvegarde : $e"),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  child: const Text(
                    "Valider le panier",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}