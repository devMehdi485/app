import 'package:flutter/material.dart';

/// Helper class pour gérer les icônes et émojis des produits par catégorie
class ProductIcons {
  // Map des catégories vers icônes Material
  static final Map<String, IconData> categoryIcons = {
    // Céréales
    'Céréales': Icons.grain,

    // Légumineuses
    'Légumineuses': Icons.spa,

    // Légumes
    'Légumes': Icons.eco,

    // Fruits
    'Fruits': Icons.apple,

    // Produits laitiers
    'Produits laitiers': Icons.water_drop_outlined,

    // Viandes & Poissons
    'Viandes & Poissons': Icons.set_meal,

    // Boissons
    'Boissons': Icons.local_drink,

    // Épices & Condiments
    'Épices & Condiments': Icons.restaurant,

    // Hygiène
    'Hygiène': Icons.clean_hands,

    // Autres / Divers
    'Autres': Icons.shopping_basket,
    'Divers': Icons.shopping_basket,
  };

  // Map des catégories vers émojis
  static final Map<String, String> categoryEmojis = {
    'Céréales': '🌾',
    'Légumineuses': '🫘',
    'Légumes': '🥬',
    'Fruits': '🍊',
    'Produits laitiers': '🥛',
    'Viandes & Poissons': '🍗',
    'Boissons': '☕',
    'Épices & Condiments': '🧂',
    'Hygiène': '🧼',
    'Autres': '📦',
    'Divers': '📦',
  };

  // Map des produits spécifiques vers leurs icônes
  static final Map<String, IconData> productSpecificIcons = {
    // Céréales
    'Riz': Icons.rice_bowl,
    'Fonio': Icons.grain,
    'Mil': Icons.grain,
    'Maïs': Icons.grass,
    'Sorgho': Icons.grain,

    // Légumineuses
    'Arachide': Icons.circle,
    'Haricot': Icons.spa,
    'Niébé': Icons.circle_outlined,
    'Pois de terre': Icons.lens_blur,

    // Légumes
    'Tomate': Icons.circle,
    'Oignon': Icons.circle_outlined,
    'Aubergine': Icons.egg,
    'Gombo': Icons.eco,
    'Piment': Icons.local_fire_department,
    'Chou': Icons.filter_vintage,

    // Fruits
    'Mangue': Icons.local_florist,
    'Orange': Icons.circle,
    'Banane': Icons.water_drop,
    'Ananas': Icons.star,
    'Papaye': Icons.eco,
    'Citron': Icons.lens,
    'Pastèque': Icons.circle,

    // Produits laitiers
    'Lait': Icons.opacity,
    'Yaourt': Icons.water_drop,
    'Fromage': Icons.square,
    'Beurre': Icons.square_rounded,

    // Viandes & Poissons
    'Poulet': Icons.egg,
    'Bœuf': Icons.set_meal,
    'Mouton': Icons.pets,
    'Poisson': Icons.water,
    'Œufs': Icons.egg_outlined,

    // Boissons
    'Café': Icons.coffee,
    'Thé': Icons.local_cafe,
    'Bissap': Icons.local_drink,
    'Jus': Icons.local_bar,
    'Eau minérale': Icons.water_drop,

    // Épices & Condiments
    'Sel': Icons.circle_outlined,
    'Soumbala': Icons.grain,
    'Cube Maggi': Icons.square,
    'Poivre': Icons.circle,
    'Gingembre': Icons.eco,
    'Ail': Icons.circle_outlined,

    // Hygiène
    'Savon': Icons.soap,
    'Dentifrice': Icons.clean_hands,
    'Shampoing': Icons.shower,
    'Papier toilette': Icons.description,
    'Eau de javel': Icons.cleaning_services,
  };

  // Map des produits spécifiques vers leurs émojis
  static final Map<String, String> productSpecificEmojis = {
    // Céréales
    'Riz': '🍚',
    'Fonio': '🌾',
    'Mil': '🌾',
    'Maïs': '🌽',
    'Sorgho': '🌾',

    // Légumineuses
    'Arachide': '🥜',
    'Haricot': '🫘',
    'Niébé': '🫘',
    'Pois de terre': '🫘',

    // Légumes
    'Tomate': '🍅',
    'Oignon': '🧅',
    'Aubergine': '🍆',
    'Gombo': '🥒',
    'Piment': '🌶️',
    'Chou': '🥬',

    // Fruits
    'Mangue': '🥭',
    'Orange': '🍊',
    'Banane': '🍌',
    'Ananas': '🍍',
    'Papaye': '🍈',
    'Citron': '🍋',
    'Pastèque': '🍉',

    // Produits laitiers
    'Lait': '🥛',
    'Yaourt': '🥛',
    'Fromage': '🧀',
    'Beurre': '🧈',

    // Viandes & Poissons
    'Poulet': '🍗',
    'Bœuf': '🥩',
    'Mouton': '🍖',
    'Poisson': '🐟',
    'Œufs': '🥚',

    // Boissons
    'Café': '☕',
    'Thé': '🍵',
    'Bissap': '🍷',
    'Jus': '🧃',
    'Eau minérale': '💧',

    // Épices & Condiments
    'Sel': '🧂',
    'Soumbala': '🌰',
    'Cube Maggi': '🧊',
    'Poivre': '⚫',
    'Gingembre': '🫚',
    'Ail': '🧄',

    // Hygiène
    'Savon': '🧼',
    'Dentifrice': '🦷',
    'Shampoing': '🧴',
    'Papier toilette': '🧻',
    'Eau de javel': '🧪',
  };

  /// Obtenir l'icône Material d'un produit (cherche produit puis catégorie)
  static IconData getIcon(String productName, {String? category}) {
    // Chercher d'abord une icône spécifique au produit
    if (productSpecificIcons.containsKey(productName)) {
      return productSpecificIcons[productName]!;
    }

    // Sinon chercher par catégorie
    if (category != null && categoryIcons.containsKey(category)) {
      return categoryIcons[category]!;
    }

    // Fallback
    return Icons.shopping_basket;
  }

  /// Obtenir l'émoji d'un produit (cherche produit puis catégorie)
  static String getEmoji(String productName, {String? category}) {
    // Chercher d'abord un émoji spécifique au produit
    if (productSpecificEmojis.containsKey(productName)) {
      return productSpecificEmojis[productName]!;
    }

    // Sinon chercher par catégorie
    if (category != null && categoryEmojis.containsKey(category)) {
      return categoryEmojis[category]!;
    }

    // Fallback
    return '📦';
  }

  /// Obtenir la couleur associée à une catégorie
  static Color getCategoryColor(String category) {
    switch (category) {
      case 'Céréales':
        return Colors.amber.shade700;
      case 'Légumineuses':
        return Colors.brown.shade600;
      case 'Légumes':
        return Colors.green.shade600;
      case 'Fruits':
        return Colors.orange.shade600;
      case 'Produits laitiers':
        return Colors.blue.shade300;
      case 'Viandes & Poissons':
        return Colors.red.shade700;
      case 'Boissons':
        return Colors.brown.shade400;
      case 'Épices & Condiments':
        return Colors.deepOrange.shade700;
      case 'Hygiène':
        return Colors.cyan.shade600;
      default:
        return Colors.grey.shade600;
    }
  }
}
