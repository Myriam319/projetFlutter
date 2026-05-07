// services/supabase_order_service.dart
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseOrderService {
  final _supabase = Supabase.instance.client;

  /// Sauvegarde une commande validée dans Supabase
  Future<void> saveOrderToSupabase(List<dynamic> products) async {
    // Calcul du total
    double total = products.fold(0.0, (sum, item) => sum + (item['price'] as num).toDouble());
    
    // Résumé des articles[cite: 9]
    String itemsSummary = products.map((p) => p['title']).join(', ');

    // Insertion dans la table 'orders' de Supabase
    await _supabase.from('orders').insert({
      'user_id': _supabase.auth.currentUser?.id, // Récupère l'ID de l'utilisateur connecté
      'items': itemsSummary,
      'total': total,
      // 'created_at' est géré automatiquement par Supabase
    });
  }
}

final orderService = SupabaseOrderService();