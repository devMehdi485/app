import 'package:flutter/material.dart';

/// Modèle pour un article du panier
class CartItem {
  final String productId;
  final String productName;
  final String supplierId;
  final String supplierName;
  final double price;
  final String unit;
  int quantity;

  CartItem({
    required this.productId,
    required this.productName,
    required this.supplierId,
    required this.supplierName,
    required this.price,
    required this.unit,
    this.quantity = 1,
  });
}

/// Provider pour gérer le panier
class CartProvider extends ChangeNotifier {
  // État
  final List<CartItem> _cartItems = [];

  // Getters
  List<CartItem> get cartItems => _cartItems;
  int get itemCount => _cartItems.length;
  double get totalPrice {
    return _cartItems.fold(
      0,
      (sum, item) => sum + (item.price * item.quantity),
    );
  }

  /// Ajouter un article au panier
  void addItem({
    required String productId,
    required String productName,
    required String supplierId,
    required String supplierName,
    required double price,
    required String unit,
    int quantity = 1,
  }) {
    print('➕ Ajout au panier: $productName');

    // Vérifier si le produit existe déjà
    final existingIndex = _cartItems.indexWhere(
      (item) => item.productId == productId && item.supplierId == supplierId,
    );

    if (existingIndex != -1) {
      // Augmenter la quantité
      _cartItems[existingIndex].quantity += quantity;
      print('🔢 Quantité augmentée: ${_cartItems[existingIndex].quantity}');
    } else {
      // Ajouter un nouvel article
      _cartItems.add(
        CartItem(
          productId: productId,
          productName: productName,
          supplierId: supplierId,
          supplierName: supplierName,
          price: price,
          unit: unit,
          quantity: quantity,
        ),
      );
      print('✅ Article ajouté au panier');
    }

    notifyListeners();
  }

  /// Retirer un article du panier
  void removeItem(int index) {
    if (index < 0 || index >= _cartItems.length) {
      print('❌ Index invalide: $index');
      return;
    }

    print('🗑️ Suppression item: ${_cartItems[index].productName}');
    _cartItems.removeAt(index);
    notifyListeners();
  }

  /// Mettre à jour la quantité d'un article
  void updateQuantity(int index, int newQuantity) {
    if (index < 0 || index >= _cartItems.length) {
      print('❌ Index invalide: $index');
      return;
    }

    if (newQuantity <= 0) {
      removeItem(index);
      return;
    }

    print(
      '🔢 Mise à jour quantité: ${_cartItems[index].productName} -> $newQuantity',
    );
    _cartItems[index].quantity = newQuantity;
    notifyListeners();
  }

  /// Vider le panier
  void clearCart() {
    print('🗑️ Panier vidé');
    _cartItems.clear();
    notifyListeners();
  }

  /// Vérifier si le panier est vide
  bool get isEmpty => _cartItems.isEmpty;

  /// Vérifier si le panier n'est pas vide
  bool get isNotEmpty => _cartItems.isNotEmpty;

  /// Obtenir le total pour un nombre d'articles
  double getItemTotal(int index) {
    if (index < 0 || index >= _cartItems.length) return 0;
    return _cartItems[index].price * _cartItems[index].quantity;
  }
}
