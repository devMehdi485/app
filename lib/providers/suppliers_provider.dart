import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/supplier_model.dart';
import '../models/supplier_product_model.dart';

class SuppliersProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();

  // État
  List<SupplierModel> _allSuppliers = [];
  SupplierModel? _currentSupplier;
  List<SupplierProductModel> _supplierProducts = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<SupplierModel> get allSuppliers => _allSuppliers;
  SupplierModel? get currentSupplier => _currentSupplier;
  List<SupplierProductModel> get supplierProducts => _supplierProducts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Charger tous les fournisseurs
  Future<void> loadAllSuppliers() async {
    print('📥 Chargement fournisseurs...');

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allSuppliers = await _db.getAllSuppliers();

      print('✅ ${_allSuppliers.length} fournisseurs chargés');

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('❌ Erreur chargement fournisseurs: $e');
      _errorMessage = 'Erreur de chargement';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Charger le fournisseur de l'utilisateur connecté
  Future<void> loadCurrentSupplier(String userId) async {
    print('📥 Chargement fournisseur pour userId: $userId');

    _isLoading = true;
    notifyListeners();

    try {
      _currentSupplier = await _db.getSupplierByUserId(userId);

      if (_currentSupplier != null) {
        print('✅ Fournisseur trouvé: ${_currentSupplier!.businessName}');

        // Charger aussi ses produits
        await loadSupplierProducts(_currentSupplier!.id);
      } else {
        print('❌ Aucun profil fournisseur trouvé');
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('❌ Erreur: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  // Créer un profil fournisseur
  Future<bool> createSupplierProfile(SupplierModel supplier) async {
    print('📝 Création profil fournisseur: ${supplier.businessName}');

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? error = await _db.createSupplier(supplier);

      if (error == null) {
        _currentSupplier = supplier;
        print('✅ Profil fournisseur créé');

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = error;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      print('❌ Erreur création: $e');
      _errorMessage = 'Erreur lors de la création';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Charger les produits d'un fournisseur
  Future<void> loadSupplierProducts(String supplierId) async {
    print('📥 Chargement produits fournisseur: $supplierId');

    _isLoading = true;
    notifyListeners();

    try {
      _supplierProducts = await _db.getSupplierProducts(supplierId);

      print('✅ ${_supplierProducts.length} produits chargés');

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('❌ Erreur: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  // Ajouter un produit au catalogue
  Future<bool> addProduct({
    required String productId,
    required double price,
    required int stock,
  }) async {
    if (_currentSupplier == null) {
      print('❌ Aucun fournisseur connecté');
      return false;
    }

    print('➕ Ajout produit: $productId');

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Créer le produit fournisseur
      SupplierProductModel newProduct = SupplierProductModel(
        id: '${_currentSupplier!.id}_$productId',
        supplierId: _currentSupplier!.id,
        productId: productId,
        price: price,
        stock: stock,
        isActive: true,
        lastUpdated: DateTime.now(),
        priceHistory: [PriceHistory(date: DateTime.now(), price: price)],
      );

      String? error = await _db.addSupplierProduct(newProduct);

      if (error == null) {
        // Ajouter à la liste locale
        _supplierProducts.add(newProduct);

        print('✅ Produit ajouté');

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = error;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      print('❌ Erreur ajout: $e');
      _errorMessage = 'Erreur lors de l\'ajout';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Mettre à jour un produit
  Future<bool> updateProduct({
    required String productId,
    double? newPrice,
    int? newStock,
    bool? isActive,
  }) async {
    print('📝 Mise à jour produit: $productId');

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Trouver le produit dans la liste
      int index = _supplierProducts.indexWhere((p) => p.id == productId);

      if (index == -1) {
        print('❌ Produit non trouvé');
        _isLoading = false;
        notifyListeners();
        return false;
      }

      SupplierProductModel product = _supplierProducts[index];

      // Créer la version mise à jour
      SupplierProductModel updatedProduct = product.copyWith(
        price: newPrice,
        stock: newStock,
        isActive: isActive,
        lastUpdated: DateTime.now(),
      );

      // Si le prix change, ajouter à l'historique
      if (newPrice != null && newPrice != product.price) {
        updatedProduct = updatedProduct.addPriceToHistory(newPrice);
      }

      String? error = await _db.updateSupplierProduct(updatedProduct);

      if (error == null) {
        // Mettre à jour la liste locale
        _supplierProducts[index] = updatedProduct;

        print('✅ Produit mis à jour');

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = error;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      print('❌ Erreur mise à jour: $e');
      _errorMessage = 'Erreur lors de la mise à jour';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Supprimer un produit
  Future<bool> deleteProduct(String productId) async {
    if (_currentSupplier == null) {
      print('❌ Aucun fournisseur connecté');
      return false;
    }

    print('🗑️ Suppression produit: $productId');

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? error = await _db.deleteSupplierProduct(
        productId,
        _currentSupplier!.id,
      );

      if (error == null) {
        // Retirer de la liste locale
        _supplierProducts.removeWhere((p) => p.id == productId);

        print('✅ Produit supprimé');

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = error;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      print('❌ Erreur suppression: $e');
      _errorMessage = 'Erreur lors de la suppression';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Obtenir les statistiques du fournisseur
  Map<String, dynamic> getStatistics() {
    if (_currentSupplier == null || _supplierProducts.isEmpty) {
      return {
        'totalProducts': 0,
        'totalStock': 0,
        'lowStockProducts': 0,
        'outOfStockProducts': 0,
      };
    }

    int totalStock = 0;
    int lowStock = 0;
    int outOfStock = 0;

    for (var product in _supplierProducts) {
      totalStock += product.stock;

      if (product.stock == 0) {
        outOfStock++;
      } else if (product.stock <= 10) {
        lowStock++;
      }
    }

    return {
      'totalProducts': _supplierProducts.length,
      'totalStock': totalStock,
      'lowStockProducts': lowStock,
      'outOfStockProducts': outOfStock,
    };
  }

  // Effacer l'erreur
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
