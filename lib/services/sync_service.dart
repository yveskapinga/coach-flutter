import 'dart:convert';
import 'dart:io';
import 'api_service.dart';
import 'database_service.dart';
import '../models/pending_action.dart';

class SyncService {
  static Future<bool> syncPendingActions() async {
    final actions = await DatabaseService.getPendingActions();
    if (actions.isEmpty) return true;

    for (final action in actions) {
      try {
        dynamic res;
        switch (action.method.toUpperCase()) {
          case 'POST':
            res = await ApiService.post(action.endpoint, jsonDecode(action.body));
            break;
          case 'PATCH':
            res = await ApiService.patch(action.endpoint, jsonDecode(action.body));
            break;
          case 'GET':
            res = await ApiService.get(action.endpoint);
            break;
        }
        await DatabaseService.deletePendingAction(action.id!);
      } on SocketException {
        return false; // Pas de connexion, on arrête
      } catch (e) {
        // Erreur API, on supprime quand même pour éviter le blocage
        await DatabaseService.deletePendingAction(action.id!);
      }
    }
    return true;
  }

  static Future<void> fetchAndCacheDays() async {
    try {
      final res = await ApiService.get('/days');
      final days = res['days'] as List<dynamic>? ?? [];
      for (final d in days) {
        await DatabaseService.insertDay(
          Day.fromJson(d),
          synced: true,
        );
      }
    } on SocketException {
      // Offline, on garde le cache
    }
  }

  static Future<void> queueAction(String method, String endpoint, Map<String, dynamic> body) async {
    await DatabaseService.insertPendingAction(PendingAction(
      method: method,
      endpoint: endpoint,
      body: jsonEncode(body),
      createdAt: DateTime.now(),
    ));
    // Essayer de sync immédiatement si online
    await syncPendingActions();
  }
}
