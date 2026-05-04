import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class RegisterPage extends StatefulWidget {
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Contrôleurs pour récupérer le texte saisi dans les champs du formulaire
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  // État local pour afficher un indicateur de chargement pendant l'appel réseau
  bool _isLoading = false;

  /// Méthode déclenchée lors de l'appui sur le bouton "S'inscrire"
  void _handleRegister() async {
    // 1. Validation basique : vérifie si tous les champs sont remplis
    if (_nameController.text.isEmpty || _emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir tous les champs")),
      );
      return;
    }

    // 2. Activation du mode chargement (affiche le spinner)
    setState(() => _isLoading = true);

    // 3. Appel du service d'authentification
    // Note : Grâce à la modification précédente de auth_service.dart, 
    // cette fonction tentera aussi de connecter l'utilisateur automatiquement.
    bool success = await authService.register(
      _nameController.text,
      _emailController.text,
      _passwordController.text,
    );

    // 4. Désactivation du mode chargement
    setState(() => _isLoading = false);

    // 5. Gestion du résultat
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Compte créé avec succès !")),
      );
      // Ferme la page actuelle et revient à la précédente (souvent la page de Login ou Home)
      Navigator.pop(context); 
    } else {
      // Affichage d'un message d'erreur en cas d'échec de l'API
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur lors de l'inscription")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Créer un compte")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Champ de saisie pour le nom
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Nom"),
            ),
            // Champ de saisie pour l'email
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: "Email"),
              keyboardType: TextInputType.emailAddress, // Optimise le clavier pour l'email
            ),
            // Champ de saisie pour le mot de passe
            TextField(
              controller: _passwordController,
              obscureText: true, // Masque les caractères saisis
              decoration: const InputDecoration(labelText: "Mot de passe"),
            ),
            const SizedBox(height: 30),
            
            // Affichage conditionnel : Spinner si chargement, sinon Bouton
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _handleRegister,
                    child: const Text("S'inscrire"),
                  ),
          ],
        ),
      ),
    );
  }

  // Bonne pratique : Libérer les contrôleurs quand le widget est détruit
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}