import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../../config/theme.dart';
import '../../providers/products_provider.dart';
import '../../services/location_service.dart';
import '../../services/database_service.dart';
import '../../widgets/product_card.dart';
import '../../widgets/loading_widget.dart';
import '../../models/product_model.dart';

/// Écran affichant les produits d'une catégorie spécifique
/// Avec options de filtres et tri
class CategoryProductsScreen extends StatefulWidget {
  const CategoryProductsScreen({super.key});

  @override
  State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  final LocationService _locationService = LocationService();
  final DatabaseService _db = DatabaseService();
  
  // Filtres
  String _sortBy = 'name'; // name, price_asc, price_desc
  double? _maxDistance; // en km
  Position? _userPosition;
  bool _isLoadingLocation = false;
  
  // Cache des prix pour le tri
  Map<String, double> _productMinPrices = {};
  Map<String, int> _productSupplierCounts = {};
  bool _isLoadingPrices = false;
  
  @override
  void initState() {
    super.initState();
    _loadProductPrices();
  }
  
  Future<void> _loadProductPrices() async {
    setState(() => _isLoadingPrices = true);
    
    try {
      final productsProvider = Provider.of<ProductsProvider>(context, listen: false);
      final products = productsProvider.allProducts;
      
      for (var product in products) {
        final prices = await _db.getProductPrices(product.id);
        if (prices.isNotEmpty) {
          prices.sort((a, b) => a.price.compareTo(b.price));
          _productMinPrices[product.id] = prices.first.price;
          _productSupplierCounts[product.id] = prices.length;
        }
      }
    } catch (e) {
      print('❌ Erreur chargement prix: $e');
    }
    
    if (mounted) {
      setState(() => _isLoadingPrices = false);
    }
  }
  
  Future<void> _requestLocation() async {
    setState(() => _isLoadingLocation = true);
    
    try {
      _userPosition = await _locationService.getCurrentPosition();
      if (_userPosition != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Position récupérée avec succès'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Impossible de récupérer la position'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('❌ Erreur localisation: $e');
    }
    
    if (mounted) {
      setState(() => _isLoadingLocation = false);
    }
  }
  
  List<ProductModel> _applySortAndFilters(List<ProductModel> products) {
    var result = List<ProductModel>.from(products);
    
    // Tri
    switch (_sortBy) {
      case 'name':
        result.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'price_asc':
        result.sort((a, b) {
          final priceA = _productMinPrices[a.id] ?? double.infinity;
          final priceB = _productMinPrices[b.id] ?? double.infinity;
          return priceA.compareTo(priceB);
        });
        break;
      case 'price_desc':
        result.sort((a, b) {
          final priceA = _productMinPrices[a.id] ?? 0;
          final priceB = _productMinPrices[b.id] ?? 0;
          return priceB.compareTo(priceA);
        });
        break;
    }
    
    return result;
  }
  
  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Filtres et Tri',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              // Tri
              const Text(
                'Trier par',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  _buildSortChip('Nom (A-Z)', 'name', setModalState),
                  _buildSortChip('Prix croissant', 'price_asc', setModalState),
                  _buildSortChip('Prix décroissant', 'price_desc', setModalState),
                ],
              ),
              const SizedBox(height: 24),
              
              // Filtre géolocalisation
              const Text(
                'Filtrer par distance',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              
              // Bouton localisation
              if (_userPosition == null)
                ElevatedButton.icon(
                  onPressed: _isLoadingLocation ? null : () async {
                    await _requestLocation();
                    setModalState(() {});
                  },
                  icon: _isLoadingLocation 
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location),
                  label: Text(_isLoadingLocation 
                    ? 'Localisation...' 
                    : 'Activer la géolocalisation'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryOrange,
                    foregroundColor: Colors.white,
                  ),
                )
              else ...[
                const Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Position active',
                      style: TextStyle(color: Colors.green),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text('Distance maximale:'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    _buildDistanceChip('Tous', null, setModalState),
                    _buildDistanceChip('5 km', 5.0, setModalState),
                    _buildDistanceChip('10 km', 10.0, setModalState),
                    _buildDistanceChip('25 km', 25.0, setModalState),
                    _buildDistanceChip('50 km', 50.0, setModalState),
                  ],
                ),
              ],
              
              const SizedBox(height: 24),
              
              // Bouton appliquer
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() {});
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryOrange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Appliquer',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildSortChip(String label, String value, StateSetter setModalState) {
    final isSelected = _sortBy == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setModalState(() => _sortBy = value);
        setState(() {});
      },
      selectedColor: AppTheme.primaryOrange.withOpacity(0.2),
      checkmarkColor: AppTheme.primaryOrange,
      labelStyle: TextStyle(
        color: isSelected ? AppTheme.primaryOrange : Colors.black87,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }
  
  Widget _buildDistanceChip(String label, double? value, StateSetter setModalState) {
    final isSelected = _maxDistance == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setModalState(() => _maxDistance = value);
        setState(() {});
      },
      selectedColor: AppTheme.primaryOrange.withOpacity(0.2),
      checkmarkColor: AppTheme.primaryOrange,
      labelStyle: TextStyle(
        color: isSelected ? AppTheme.primaryOrange : Colors.black87,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String category =
        ModalRoute.of(context)!.settings.arguments as String;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(category),
        backgroundColor: AppTheme.primaryOrange,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Bouton filtres
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.filter_list),
                onPressed: _showFilterBottomSheet,
                tooltip: 'Filtres',
              ),
              if (_sortBy != 'name' || _maxDistance != null)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Colors.yellow,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Consumer<ProductsProvider>(
        builder: (context, productsProvider, child) {
          // Filtrer les produits par catégorie
          var products = productsProvider.allProducts
              .where((p) => p.category == category)
              .toList();
          
          // Appliquer tri et filtres
          products = _applySortAndFilters(products);

          if (productsProvider.isLoading || _isLoadingPrices) {
            return const LoadingWidget(message: 'Chargement des produits...');
          }

          if (products.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.inventory_2_outlined,
                      size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'Aucun produit dans cette catégorie',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Barre d'info filtres actifs
              if (_sortBy != 'name' || _maxDistance != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: AppTheme.primaryOrange.withOpacity(0.1),
                  child: Row(
                    children: [
                      const Icon(Icons.filter_alt, size: 18, color: AppTheme.primaryOrange),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _getActiveFiltersText(),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.primaryOrange,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _sortBy = 'name';
                            _maxDistance = null;
                          });
                        },
                        child: const Text('Réinitialiser'),
                      ),
                    ],
                  ),
                ),
              
              // Grille de produits
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.72,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return ProductCard(
                      product: product,
                      lowestPrice: _productMinPrices[product.id],
                      suppliersCount: _productSupplierCounts[product.id],
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/consumer/product-detail',
                          arguments: {'productId': product.id},
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
  
  String _getActiveFiltersText() {
    List<String> filters = [];
    
    if (_sortBy == 'price_asc') filters.add('Prix croissant');
    if (_sortBy == 'price_desc') filters.add('Prix décroissant');
    if (_maxDistance != null) filters.add('< ${_maxDistance!.toInt()} km');
    
    return filters.join(' • ');
  }
}
