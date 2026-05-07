import 'dart:convert'; 
// Permet de convertir du texte JSON en objets Dart (jsonDecode)

import 'package:http/http.dart' as http; 
// Bibliothèque HTTP pour faire des requêtes GET, POST, etc.

class ProductService {
  // URL de base de l'API qui fournit les produits
  final String baseUrl = "https://api.escuelajs.co/api/v1/products";

  // Fonction asynchrone qui récupère la liste des produits depuis l'API
  Future<List<dynamic>> fetchProducts() async {
    // Envoie une requête GET à l'API
    final response = await http.get(Uri.parse(baseUrl));

    // Si la requête réussit (code 200 = OK)
    if (response.statusCode == 200) {
      // On convertit le JSON reçu en liste d'objets Dart
      return jsonDecode(response.body);
    } else {
      // Sinon, on renvoie une erreur
      throw Exception("Erreur lors du chargement des produits");
    }
  }
}
