import 'package:flutter/material.dart';
import '../services/product_service.dart';
import '../services/favorites_service.dart';
import 'product_detail_page.dart';

class FavoritesPage extends StatefulWidget {
  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  // Variable pour stocker le futur du chargement des favoris
  Future<void>? _loadFuture;

  @override
  void initState() {
    super.initState();
    // On initialise le chargement des favoris depuis le stockage local 
    // dès la création de la page pour éviter de perdre les données.
    _loadFuture = favoritesService.loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Mes favoris")),
      // FutureBuilder permet de construire l'interface en fonction de données asynchrones
      body: FutureBuilder(
        // Future.wait attend que TOUTES les requêtes dans la liste soient terminées
        future: Future.wait([
          ProductService().fetchProducts(), // Récupère tous les produits de l'API
          _loadFuture!,                     // Attend la fin du chargement des IDs favoris
        ]),
        builder: (context, snapshot) {
          // Pendant que les données chargent, on affiche un indicateur de progression
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          // snapshot.data![0] contient le résultat de fetchProducts()
          final products = snapshot.data![0] as List;
          
          // On récupère la liste des IDs favoris stockés dans le service
          final favIds = favoritesService.favorites;
          
          // FILTRAGE : On ne garde que les produits dont l'ID est présent dans nos favoris
          final favProducts =
              products.where((p) => favIds.contains(p["id"])).toList();

          // Si après filtrage la liste est vide, on affiche un message informatif
          if (favProducts.isEmpty) {
            return Center(child: Text("Aucun favori pour le moment"));
          }

          // Construction de la liste défilante des favoris
          return ListView.builder(
            itemCount: favProducts.length,
            itemBuilder: (context, index) {
              final product = favProducts[index];

              return ListTile(
                leading: Image.network(product["images"][0]), // Miniature du produit
                title: Text(product["title"]),
                subtitle: Text("${product["price"]} €"),
                onTap: () {
                  // Navigation vers le détail du produit
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailPage(product: product),
                    ),
                  ).then((_) {
                    // .then() s'exécute quand on revient de la page détail.
                    // setState() force la page à se redessiner au cas où l'utilisateur
                    // aurait retiré le produit des favoris sur l'écran précédent.
                    setState(() {});
                  });
                },
              );
            },
          );
        },
      ),
    );
  }
}
