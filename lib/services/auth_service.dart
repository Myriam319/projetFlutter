// services/auth_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Classe gérant la logique d'authentification et la persistance du jeton (token)
class AuthService {
  // URL de base de l'API Platzi Fake Store
  final String baseUrl = "https://api.escuelajs.co/api/v1";
  
  // Variable privée stockant le jeton en mémoire vive pendant que l'app tourne
  String? _token;

  // Getters pour accéder à l'état d'authentification depuis l'interface UI
  bool get isAuthenticated => _token != null;
  String? get token => _token;

  /// Méthode d'initialisation à appeler au démarrage (main.dart)
  /// Elle garantit que le token est récupéré avant l'affichage du premier écran.
  Future<void> init() async {
    await loadToken();
  }

  /// Récupère le token sauvegardé dans la mémoire physique du téléphone
  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    // On récupère la chaîne de caractères associée à la clé 'auth_token'
    _token = prefs.getString('auth_token');
    print("Token chargé depuis le stockage : $_token");
  }

  /// Gère la connexion de l'utilisateur
  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/auth/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "password": password,
        }),
      );

      // Si le serveur renvoie un succès (200 ou 201)
      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // 1. On stocke le token en mémoire vive
        _token = data["access_token"];
        
        // 2. On sauvegarde le token de façon permanente (SharedPreferences)
        // C'est cette étape qui évite de se reconnecter à chaque redémarrage.
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', _token!);
        
        return true;
      } else {
        print("Erreur Login: ${response.statusCode} - ${response.body}");
        return false;
      }
    } catch (e) {
      print("Erreur réseau Login: $e");
      return false;
    }
  }

  /// Gère la création d'un nouveau compte
  Future<bool> register(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/users/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": name,
          "email": email,
          "password": password,
          "avatar": "https://picsum.photos/800" // Image par défaut obligatoire pour cette API
        }),
      );
      
      if (response.statusCode == 201) {
        // Une fois inscrit, on appelle automatiquement la méthode login()
        // pour récupérer le token et le sauvegarder immédiatement.
        return await login(email, password);
      } else {
        print("Erreur Register: ${response.statusCode} - ${response.body}");
        return false;
      }
    } catch (e) {
      print("Erreur réseau Register: $e");
      return false;
    }
  }

  /// Supprime les informations de connexion
  Future<void> logout() async {
    // 1. On vide la variable en mémoire vive
    _token = null;
    
    // 2. On supprime le jeton du stockage physique du téléphone
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }
}

/// Création d'une instance unique (Singleton) pour utiliser 'authService' partout
final authService = AuthService();