import 'package:flutter/material.dart';

/// 🔧 FONCTIONS HELPER UTILITAIRES
class AppHelpers {
  /// Afficher un SnackBar d'erreur
  static void showErrorSnackbar(BuildContext context, String message) {
    print('❌ Erreur: $message');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Afficher un SnackBar de succès
  static void showSuccessSnackbar(BuildContext context, String message) {
    print('✅ Succès: $message');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Afficher un SnackBar d'info
  static void showInfoSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.blue,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Afficher un dialogue de confirmation
  static Future<bool> showConfirmationDialog(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'Confirmer',
    String cancelText = 'Annuler',
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(cancelText),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirmText),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// Afficher un dialogue d'erreur
  static void showErrorDialog(
    BuildContext context, {
    required String message,
    required String title,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Naviguer vers une route
  static void navigateTo(BuildContext context, String routeName,
      {Object? arguments}) {
    print('🔀 Navigation vers: $routeName');
    Navigator.pushNamed(context, routeName, arguments: arguments);
  }

  /// Naviguer avec remplacement
  static void navigateAndReplace(BuildContext context, String routeName,
      {Object? arguments}) {
    print('🔄 Navigation avec remplacement vers: $routeName');
    Navigator.pushReplacementNamed(context, routeName, arguments: arguments);
  }

  /// Revenir à l'écran précédent
  static void goBack(BuildContext context) {
    Navigator.pop(context);
  }

  /// Vérifier la connexion internet (basique)
  static bool isConnected() {
    // À implémenter avec connectivity_plus si nécessaire
    return true;
  }

  /// Log pour le debugging
  static void log(String message, {String prefix = '🔍'}) {
    print('$prefix $message');
  }

  /// Log d'erreur
  static void logError(String message, dynamic error,
      {StackTrace? stackTrace}) {
    print('❌ ERREUR: $message');
    print('📍 Détail: $error');
    if (stackTrace != null) {
      print('📍 Stack: $stackTrace');
    }
  }

  /// Générer un ID unique
  static String generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  /// Obtenir un texte en français pour un état
  static String getStatusText(String status) {
    final statusMap = {
      'loading': '⏳ Chargement...',
      'success': '✅ Succès',
      'error': '❌ Erreur',
      'empty': '📭 Aucune donnée',
    };
    return statusMap[status] ?? status;
  }
}
