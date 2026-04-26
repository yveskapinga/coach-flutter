# Coach Life — Application Flutter

Application mobile complète pour la discipline personnelle, avec support **hors ligne** et **synchronisation en arrière-plan**.

## ✅ Fonctionnalités

- **Auth** : Login / Register / Logout avec JWT
- **Journée** : Création, Morning, Execution, Evening, Gratitude, Score
- **Hors ligne** : SQLite local (`sqflite`) avec cache automatique
- **Sync** : File d'actions en attente (`pending_actions`) + sync automatique
- **Notifications** : Rappels push locaux (`flutter_local_notifications`)
- **Stats** : Patterns et tendances sur 30 jours

## 📁 Architecture

```
lib/
├── main.dart
├── models/
│   ├── user.dart
│   ├── day.dart
│   ├── day_entry.dart
│   └── pending_action.dart
├── services/
│   ├── api_service.dart       ← HTTP vers backend
│   ├── database_service.dart  ← SQLite local
│   ├── sync_service.dart      ← Logique de sync
│   └── notification_service.dart
├── providers/
│   └── auth_provider.dart     ← État global auth
└── screens/
    ├── login_screen.dart
    ├── register_screen.dart
    ├── dashboard_screen.dart
    ├── day_detail_screen.dart
    ├── morning_screen.dart
    ├── execution_screen.dart
    ├── evening_screen.dart
    ├── gratitude_screen.dart
    ├── score_screen.dart
    ├── patterns_screen.dart
    └── profile_screen.dart
```

## 🚀 Lancer l'application

### Prérequis

- Flutter SDK >= 3.0.0
- Backend Coach-Life démarré sur `http://localhost:3001`

### Android Emulator

Modifier `lib/services/api_service.dart` :
```dart
static const String baseUrl = 'http://10.0.2.2:3001';
```

### iOS Simulator / Web

```dart
static const String baseUrl = 'http://localhost:3001';
```

### Commandes

```bash
cd coach-flutter
flutter pub get
flutter run
```

## 🔄 Synchronisation hors ligne

1. Quand l'app est hors ligne, les actions (POST/PATCH) sont stockées dans `pending_actions` (SQLite).
2. Au prochain `fetchAndCacheDays()` ou lors d'un pull-to-refresh, `syncPendingActions()` est appelé.
3. Les actions en attente sont envoyées au backend dans l'ordre, puis supprimées du cache local.

## 🔔 Notifications

- Bouton "Tester notification" dans le Profil
- Notifications planifiées possibles via `Workmanager` (configurable)

## 🎨 Design

- Theme sombre mobile-first
- Couleurs : `#0F172A` (background), `#38BDF8` (primary)
