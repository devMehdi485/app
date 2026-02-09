class AppConstants {
  // Informations app
  static const String appName = 'Comparateur';
  static const String appVersion = '1.0.0';

  // Devise
  static const String currency = 'FCFA';

  // Catégories de produits
  static const List<Map<String, dynamic>> categories = [
    {'id': 'cereales', 'name': 'Céréales', 'icon': '🌾'},
    {'id': 'condiments', 'name': 'Condiments', 'icon': '🧂'},
    {'id': 'hygiene', 'name': 'Hygiène', 'icon': '🧼'},
    {'id': 'laitiers', 'name': 'Produits laitiers', 'icon': '🥛'},
    {'id': 'legumineuses', 'name': 'Légumineuses', 'icon': '🫘'},
    {'id': 'boissons', 'name': 'Boissons', 'icon': '☕'},
    {'id': 'divers', 'name': 'Divers', 'icon': '📦'},
    {'id': 'tous', 'name': 'Tout', 'icon': '🛒'},
  ];

  // Unités de mesure
  static const List<String> units = [
    'kg',
    'L',
    'pièce',
    'g',
    'mL',
    'boîte',
    'lot',
  ];

  // Options de distance pour filtres
  static const List<Map<String, dynamic>> distanceOptions = [
    {'value': 1.0, 'label': '1 km'},
    {'value': 2.0, 'label': '2 km'},
    {'value': 5.0, 'label': '5 km'},
    {'value': 10.0, 'label': '10 km'},
    {'value': 100.0, 'label': 'Tout Ouaga'},
  ];

  // Options de tri
  static const List<Map<String, String>> sortOptions = [
    {'value': 'price_asc', 'label': 'Prix croissant'},
    {'value': 'price_desc', 'label': 'Prix décroissant'},
    {'value': 'distance', 'label': 'Distance'},
    {'value': 'popularity', 'label': 'Popularité'},
  ];

  // Stock minimum fournisseur
  static const int minimumSupplierStock = 50;

  // Seuils stock
  static const int lowStockThreshold = 10;
  static const int outOfStockThreshold = 0;

  // Configuration Google Maps
  static const double defaultLatitude = 12.3657;
  static const double defaultLongitude = -1.5339;
  static const double defaultZoom = 12.0;

  // Messages d'erreur
  static const String errorGeneric = 'Une erreur est survenue';
  static const String errorNetwork = 'Problème de connexion internet';
  static const String errorAuth = 'Identifiants incorrects';
  static const String errorPermissionLocation =
      'Permission de localisation refusée';

  // Messages succès
  static const String successLogin = 'Connexion réussie';
  static const String successSignup = 'Compte créé avec succès';
  static const String successProductAdded = 'Produit ajouté';
  static const String successProductUpdated = 'Produit mis à jour';
  static const String successProductDeleted = 'Produit supprimé';

  // Durées animations
  static const Duration splashDuration = Duration(seconds: 2);
  static const Duration snackbarDuration = Duration(seconds: 3);

  // Limites
  static const int maxProductNameLength = 50;
  static const int maxDescriptionLength = 200;
  static const int maxImageSizeMB = 5;

  // Formats
  static String formatPrice(double price) {
    return '${price.toStringAsFixed(0)} $currency';
  }

  static String formatDistance(double distanceKm) {
    if (distanceKm < 1) {
      return '${(distanceKm * 1000).toInt()} m';
    }
    return '${distanceKm.toStringAsFixed(1)} km';
  }

  static String formatStock(int stock) {
    if (stock <= outOfStockThreshold) return 'Rupture';
    if (stock <= lowStockThreshold) return 'Stock bas';
    return 'En stock';
  }
}
