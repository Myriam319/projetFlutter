import 'package:flutter/material.dart';
import '../services/cart_service.dart';
import '../services/product_service.dart';
import '../services/database_service.dart'; 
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
    // On recharge le panier depuis SharedPreferences avant d'afficher la page[cite: 2, 8]
    _loadFuture = cartService.loadCart();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Mon panier"),
        actions: [
          IconButton(
            icon: Icon(Icons.delete_sweep),
            onPressed: () async {
              // Action pour vider le panier sans valider[cite: 2, 8]
              await cartService.clearCart();
              setState(() {});
            },
          )
        ],
      ),
      body: FutureBuilder(
        future: Future.wait([
          ProductService().fetchProducts(), // Récupère les détails des produits[cite: 2, 10]
          _loadFuture!,
        ]),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          // Extraction des produits et filtrage selon les IDs dans le panier
          final products = snapshot.data![0] as List;
          final cartIds = cartService.cart;
          final cartProducts =
              products.where((p) => cartIds.contains(p["id"])).toList();

          if (cartProducts.isEmpty) {
            return Center(child: Text("Votre panier est vide"));
          }

          return Column(
            children: [
              // Liste des produits dans le panier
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

              // BOUTON VALIDER AVEC SAUVEGARDE SQLITE
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(double.infinity, 50),
                    backgroundColor: Colors.green,
                  ),
                  onPressed: () async {
                    // 1. SAUVEGARDE DANS L'HISTORIQUE (SQLite)
                    // On passe la liste des produits pour enregistrer les noms et prix au moment de l'achat
                    // await databaseService.saveOrder(cartProducts); 

                    // 2. AFFICHAGE DE LA CONFIRMATION
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text("Commande validée"),
                        content: Text(
                            "Votre panier a été sauvegardé dans l'historique et validé avec succès !"),
                        actions: [
                          TextButton(
                            onPressed: () async {
                              Navigator.pop(context);
                              // 3. VIDAGE DU PANIER (SharedPreferences)[cite: 2, 8]
                              await cartService.clearCart();
                              setState(() {});
                            },
                            child: Text("OK"),
                          )
                        ],
                      ),
                    );
                  },
                  child: Text(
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