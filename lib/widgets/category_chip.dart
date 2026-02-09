import 'package:flutter/material.dart';
import '../config/theme.dart';

/// Chip de catégorie cliquable
/// Utilisé pour filtrer les produits par catégorie
class CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryChip({
    super.key,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        print('🏷️ Catégorie sélectionnée: $label (selected: $isSelected)');
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : Colors.grey.shade300,
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : AppTheme.primaryColor,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? Colors.white : AppTheme.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Grid de catégories horizontal scrollable
class CategoryChipList extends StatelessWidget {
  final List<CategoryItem> categories;
  final String? selectedCategory;
  final Function(String) onCategorySelected;

  const CategoryChipList({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    print('🏷️ CategoryChipList: ${categories.length} catégories');

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = selectedCategory == category.name;

          return CategoryChip(
            label: category.name,
            icon: category.icon,
            isSelected: isSelected,
            onTap: () => onCategorySelected(category.name),
          );
        },
      ),
    );
  }
}

/// Modèle pour une catégorie
class CategoryItem {
  final String name;
  final IconData icon;

  const CategoryItem({required this.name, required this.icon});
}

/// Catégories prédéfinies (correspondant à constants.dart)
class AppCategories {
  static const List<CategoryItem> all = [
    CategoryItem(name: 'Tout', icon: Icons.shopping_basket),
    CategoryItem(name: 'Céréales', icon: Icons.rice_bowl),
    CategoryItem(name: 'Condiments', icon: Icons.cookie),
    CategoryItem(name: 'Hygiène', icon: Icons.cleaning_services),
    CategoryItem(name: 'Produits laitiers', icon: Icons.icecream),
    CategoryItem(name: 'Légumineuses', icon: Icons.eco),
    CategoryItem(name: 'Boissons', icon: Icons.local_drink),
    CategoryItem(name: 'Divers', icon: Icons.category),
  ];

  /// Obtenir l'icône d'une catégorie par son nom
  static IconData getIcon(String categoryName) {
    try {
      return all.firstWhere((cat) => cat.name == categoryName).icon;
    } catch (e) {
      print('⚠️ Icône non trouvée pour catégorie: $categoryName');
      return Icons.category;
    }
  }
}
