import 'package:flutter/material.dart';
import '../services/product_service.dart';
import '../services/favorites_service.dart';
import 'product_detail_page.dart';

class FavoritesPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final favIds = favoritesService.favorites;

    return Scaffold(
      appBar: AppBar(title: Text("Mes favoris")),
      body: FutureBuilder(
        future: ProductService().fetchProducts(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

          final products = snapshot.data as List;
          final favProducts = products.where((p) => favIds.contains(p["id"])).toList();

          if (favProducts.isEmpty) {
            return Center(child: Text("Aucun favori pour le moment"));
          }

          return ListView.builder(
            itemCount: favProducts.length,
            itemBuilder: (context, index) {
              final product = favProducts[index];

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
