import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/location_service.dart';
import '../models/product_model.dart';
import '../models/supplier_product_model.dart';
import '../models/supplier_model.dart';

class ProductsProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  final LocationService _location = LocationService();

  // État
  List<ProductModel> _allProducts = [];
  List<ProductModel> _filteredProducts = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Filtres actifs
  String _searchQuery = '';
  String _selectedCategory = 'tous';
  double? _maxDistance;
  double? _userLat;
  double? _userLon;

  // Getters
  List<ProductModel> get allProducts => _allProducts;
  List<ProductModel> get filteredProducts => _filteredProducts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  // Charger tous les produits
  Future<void> loadAllProducts() async {
    print('📥 Chargement de tous les produits...');

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allProducts = await _db.getAllProducts();
      _filteredProducts = List.from(_allProducts);

      print('✅ ${_allProducts.length} produits chargés');

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('❌ Erreur chargement produits: $e');
      _errorMessage = 'Erreur de chargement';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Rechercher des produits
  Future<void> searchProducts(String query) async {
    print('🔍 Recherche: $query');

    _searchQuery = query;

    if (query.isEmpty) {
      // Si recherche vide, réinitialiser
      _filteredProducts = List.from(_allProducts);
      _applyFilters();
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      List<ProductModel> results = await _db.searchProducts(query);
      _filteredProducts = results;

      print('✅ ${results.length} résultats trouvés');

      _applyFilters();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('❌ Erreur recherche: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  // Filtrer par catégorie
  void filterByCategory(String category) {
    print('📂 Filtre catégorie: $category');

    _selectedCategory = category;

    if (category == 'tous') {
      _filteredProducts = List.from(_allProducts);
    } else {
      _filteredProducts = _allProducts
          .where((product) => product.category == category)
          .toList();
    }

    _applyFilters();
    notifyListeners();
  }

  // Définir la position utilisateur pour filtres distance
  void setUserLocation(double lat, double lon) {
    print('📍 Position utilisateur: $lat, $lon');
    _userLat = lat;
    _userLon = lon;
    notifyListeners();
  }

  // Filtrer par distance maximale
  void filterByDistance(double? maxDistanceKm) {
    print('📏 Filtre distance: $maxDistanceKm km');
    _maxDistance = maxDistanceKm;
    _applyFilters();
    notifyListeners();
  }

  // Appliquer tous les filtres actifs
  void _applyFilters() {
    // Pour l'instant, les filtres de distance seront appliqués
    // au niveau de la comparaison de prix (product_detail_screen)
    // car on a besoin des fournisseurs
    print('🔧 Filtres appliqués');
  }

  // Réinitialiser tous les filtres
  void resetFilters() {
    print('🔄 Réinitialisation filtres');

    _searchQuery = '';
    _selectedCategory = 'tous';
    _maxDistance = null;
    _filteredProducts = List.from(_allProducts);

    notifyListeners();
  }

  // Récupérer les prix d'un produit avec distances
  Future<List<Map<String, dynamic>>> getProductPricesWithDistance(
    String productId,
  ) async {
    print('💰 Récupération prix pour produit: $productId');

    try {
      // Récupérer les prix
      List<SupplierProductModel> prices = await _db.getProductPrices(productId);

      // Récupérer les infos fournisseurs
      List<Map<String, dynamic>> pricesWithInfo = [];

      for (var price in prices) {
        SupplierModel? supplier = await _db.getSupplier(price.supplierId);

        if (supplier != null) {
          // Calculer distance si position utilisateur disponible
          double? distance;
          if (_userLat != null && _userLon != null) {
            distance = _location.calculateDistance(
              _userLat!,
              _userLon!,
              supplier.location.latitude,
              supplier.location.longitude,
            );
          }

          pricesWithInfo.add({
            'price': price,
            'supplier': supplier,
            'distance': distance,
          });
        }
      }

      // Trier par prix croissant
      pricesWithInfo.sort(
        (a, b) => a['price'].price.compareTo(b['price'].price),
      );

      print('✅ ${pricesWithInfo.length} prix avec infos fournisseurs');
      return pricesWithInfo;
    } catch (e) {
      print('❌ Erreur récupération prix: $e');
      return [];
    }
  }

  // Charger un produit spécifique par ID
  Future<void> loadProductById(String productId) async {
    print('📦 Chargement produit: $productId');
    // Les produits sont déjà chargés via loadAllProducts()
    // Cette méthode est un placeholder pour compatibilité
    // Si besoin de chargement individualisé, ajouter logique ici
  }

  // Récupérer les produits fournisseur pour un produit
  Future<List<SupplierProductModel>> getSupplierProductsByProductId(
    String productId,
  ) async {
    print('📦 Récupération produits fournisseur pour: $productId');

    try {
      List<SupplierProductModel> products =
          await _db.getProductPrices(productId);
      print('✅ ${products.length} fournisseurs trouvés');
      return products;
    } catch (e) {
      print('❌ Erreur récupération: $e');
      return [];
    }
  }

  // Effacer l'erreur
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
