import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/products_provider.dart';
import '../../widgets/search_bar_widget.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/product_card.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/empty_state_widget.dart';

/// Écran de recherche de produits
/// Barre de recherche + Filtres catégorie + Résultats
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'Tout';
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    print('🔍 SearchScreen initialisé');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    print('🔍 Recherche: "$query"');
    setState(() {
      _searchQuery = query.toLowerCase();
      _isSearching = query.isNotEmpty;
    });
  }

  void _onCategorySelected(String category) {
    print('🏷️ Catégorie filtre: $category');
    setState(() {
      _selectedCategory = category;
    });
  }

  void _onProductTap(String productId) {
    print('📦 Produit sélectionné: $productId');
    Navigator.of(
      context,
    ).pushNamed('/consumer/product-detail',
        arguments: {'productId': productId});
  }

  void _clearSearch() {
    print('🗑️ Recherche effacée');
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _isSearching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textDark),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Rechercher',
          style: TextStyle(
            color: AppTheme.textDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (_isSearching)
            IconButton(
              icon: const Icon(Icons.clear, color: AppTheme.textDark),
              onPressed: _clearSearch,
              tooltip: 'Effacer',
            ),
        ],
      ),
      body: Column(
        children: [
          // Barre de recherche
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: SearchBarWidget(
              hintText: 'Rechercher un produit...',
              onSearch: _onSearch,
              controller: _searchController,
              showFilterButton: false,
            ),
          ),

          // Filtres catégories
          Container(
            color: Colors.white,
            padding: const EdgeInsets.only(bottom: 16),
            child: CategoryChipList(
              categories: AppCategories.all,
              selectedCategory: _selectedCategory,
              onCategorySelected: _onCategorySelected,
            ),
          ),

          const SizedBox(height: 8),

          // Résultats
          Expanded(child: _buildSearchResults()),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    return Consumer<ProductsProvider>(
      builder: (context, productsProvider, child) {
        if (productsProvider.isLoading) {
          return const LoadingWidget(message: 'Recherche en cours...');
        }

        var products = productsProvider.allProducts;

        // Filtre par recherche
        if (_searchQuery.isNotEmpty) {
          products = products.where((p) {
            return p.name.toLowerCase().contains(_searchQuery) ||
                p.category.toLowerCase().contains(_searchQuery);
          }).toList();
          print('🔍 ${products.length} résultats pour "$_searchQuery"');
        }

        // Filtre par catégorie
        if (_selectedCategory != 'Tout') {
          products =
              products.where((p) => p.category == _selectedCategory).toList();
          print('🏷️ ${products.length} produits dans $_selectedCategory');
        }

        // État vide
        if (products.isEmpty) {
          if (_searchQuery.isNotEmpty) {
            return EmptyStates.noSearchResults(query: _searchQuery);
          }
          return EmptyStates.noProducts();
        }

        // Afficher résultats
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Compteur résultats
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                '${products.length} produit${products.length > 1 ? 's' : ''} trouvé${products.length > 1 ? 's' : ''}',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textDark.withValues(alpha: 0.6),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            // Grid produits
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  return ProductCard(
                    product: product,
                    onTap: () => _onProductTap(product.id),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
