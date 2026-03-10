import 'dart:convert';
import 'package:http/http.dart' as http;

class ProductService {
  final String baseUrl = "https://api.escuelajs.co/api/v1/products";

  Future<List<dynamic>> fetchProducts() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur lors du chargement des produits");
    }
  }
}
