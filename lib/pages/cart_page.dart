import 'package:flutter/material.dart';
import '../services/cart_service.dart';
import '../services/product_service.dart';
import 'product_detail_page.dart';

class CartPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cartIds = cartService.cart;

    return Scaffold(
      appBar: AppBar(
        title: Text("Mon panier"),
        actions: [
          IconButton(
            icon: Icon(Icons.check),
            onPressed: () async {
              await cartService.clearCart();
              Navigator.pop(context);
            },
          )
        ],
      ),
      body: FutureBuilder(
        future: ProductService().fetchProducts(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

          final products = snapshot.data as List;
          final cartProducts = products.where((p) => cartIds.contains(p["id"])).toList();

          if (cartProducts.isEmpty) {
            return Center(child: Text("Votre panier est vide"));
          }

          return ListView.builder(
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
                      builder: (_) => ProductDetailPage(product: product),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
