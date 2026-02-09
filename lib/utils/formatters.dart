import 'package:intl/intl.dart';

/// 💰 FORMATTERS DE DONNÉES
class Formatters {
  /// Formater un prix en FCFA
  static String formatPrice(double price) {
    return '${price.toStringAsFixed(0)} FCFA';
  }

  /// Formater une distance
  static String formatDistance(double distanceKm) {
    if (distanceKm < 1) {
      return '${(distanceKm * 1000).toInt()} m';
    }
    return '${distanceKm.toStringAsFixed(1)} km';
  }

  /// Formater une date
  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy', 'fr_FR').format(date);
  }

  /// Formater une heure
  static String formatTime(DateTime time) {
    return DateFormat('HH:mm', 'fr_FR').format(time);
  }

  /// Formater date et heure
  static String formatDateTime(DateTime dateTime) {
    return DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(dateTime);
  }

  /// Formater un stock
  static String formatStock(int stock) {
    if (stock == 0) return '❌ Rupture';
    if (stock <= 10) return '⚠️ Stock bas ($stock)';
    return '✅ En stock ($stock)';
  }

  /// Formater un statut de commande
  static String formatOrderStatus(String status) {
    switch (status) {
      case 'pending':
        return '⏳ En attente';
      case 'confirmed':
        return '✅ Confirmée';
      case 'delivered':
        return '📦 Livrée';
      case 'cancelled':
        return '❌ Annulée';
      default:
        return status;
    }
  }

  /// Formater le rôle utilisateur
  static String formatRole(String role) {
    return role == 'supplier' ? 'Fournisseur' : 'Consommateur';
  }

  /// Tronquer un texte
  static String truncateText(String text, {int maxLength = 50}) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  /// Capitaliser la première lettre
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return '${text[0].toUpperCase()}${text.substring(1)}';
  }

  /// Formater un nombre avec séparateurs
  static String formatNumber(num number) {
    return NumberFormat('#,##0', 'fr_FR').format(number);
  }
}
