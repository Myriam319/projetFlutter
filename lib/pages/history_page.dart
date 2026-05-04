import 'package:flutter/material.dart';
import '../services/database_service.dart';

class HistoryPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Historique des commandes"),
        backgroundColor: Colors.orange, // Couleur assortie au bouton de la liste
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        // On appelle la méthode qui lit la table 'orders' dans SQLite[cite: 10, 14]
        future: databaseService.getOrderHistory(),
        builder: (context, snapshot) {
          // 1. État pendant le chargement
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          // 2. État si une erreur survient
          if (snapshot.hasError) {
            return Center(child: Text("Erreur lors de la lecture : ${snapshot.error}"));
          }

          // 3. État si l'historique est vide
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text("Aucune commande dans l'historique", 
                       style: TextStyle(fontSize: 16, color: Colors.grey)),
                ],
              ),
            );
          }

          final orders = snapshot.data!;

          // 4. Affichage de la liste des commandes[cite: 14]
          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              
              // Formatage simple de la date ISO8601 enregistrée[cite: 10, 14]
              final String fullDate = order['date'] ?? "";
              final String displayDate = fullDate.split('T')[0];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                elevation: 2,
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.green,
                    child: Icon(Icons.check, color: Colors.white),
                  ),
                  title: Text(
                    "Commande #${order['id']} - $displayDate",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      "Articles : ${order['items']}\nTotal : ${order['total']} €",
                      style: const TextStyle(height: 1.4),
                    ),
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}