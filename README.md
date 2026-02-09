# comparateur_prix_ouaga

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Seed data and reseed behavior

Par défaut l'application ne ré-exécute pas le reseed à chaque lancement pour
éviter d'alourdir le démarrage. Si vous avez besoin de forcer le reseed (p.ex.
pour du débogage), définissez la clé SharedPreferences `forceReseed` à `true`
ou appelez directement `DatabaseService().initializeSeedData(force: true)`.
