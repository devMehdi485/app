import 'package:cloud_firestore/cloud_firestore.dart';

class SupplierProductModel {
  final String id; // Format: supplierId_productId
  final String supplierId;
  final String productId;
  final double price;
  final int stock;
  final bool isActive;
  final DateTime lastUpdated;
  final List<PriceHistory> priceHistory;

  SupplierProductModel({
    required this.id,
    required this.supplierId,
    required this.productId,
    required this.price,
    required this.stock,
    this.isActive = true,
    required this.lastUpdated,
    this.priceHistory = const [],
  });

  // Depuis Firestore
  factory SupplierProductModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    List<PriceHistory> history = [];
    if (data['priceHistory'] != null) {
      history = (data['priceHistory'] as List)
          .map((item) => PriceHistory.fromMap(item))
          .toList();
    }

    return SupplierProductModel(
      id: doc.id,
      supplierId: data['supplierId'] ?? '',
      productId: data['productId'] ?? '',
      price: data['price']?.toDouble() ?? 0.0,
      stock: (data['stock'] as num?)?.toInt() ?? 0,
      isActive: data['isActive'] ?? true,
      lastUpdated: (data['lastUpdated'] as Timestamp).toDate(),
      priceHistory: history,
    );
  }

  // Vers Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'supplierId': supplierId,
      'productId': productId,
      'price': price,
      'stock': stock,
      'isActive': isActive,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
      'priceHistory': priceHistory.map((h) => h.toMap()).toList(),
    };
  }

  // Depuis JSON (pour seed data)
  factory SupplierProductModel.fromJson(Map<String, dynamic> json) {
    List<PriceHistory> history = [];
    if (json['priceHistory'] != null) {
      history = (json['priceHistory'] as List)
          .map((item) => PriceHistory.fromMap(item))
          .toList();
    }

    return SupplierProductModel(
      id: '${json['supplierId']}_${json['productId']}',
      supplierId: json['supplierId'] ?? '',
      productId: json['productId'] ?? '',
      price: json['price']?.toDouble() ?? 0.0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      isActive: json['isActive'] ?? true,
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'])
          : DateTime.now(),
      priceHistory: history,
    );
  }

  // Copie avec modifications
  SupplierProductModel copyWith({
    String? id,
    String? supplierId,
    String? productId,
    double? price,
    int? stock,
    bool? isActive,
    DateTime? lastUpdated,
    List<PriceHistory>? priceHistory,
  }) {
    return SupplierProductModel(
      id: id ?? this.id,
      supplierId: supplierId ?? this.supplierId,
      productId: productId ?? this.productId,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      isActive: isActive ?? this.isActive,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      priceHistory: priceHistory ?? this.priceHistory,
    );
  }

  // Ajouter une entrée dans l'historique
  SupplierProductModel addPriceToHistory(double newPrice) {
    List<PriceHistory> updatedHistory = List.from(priceHistory);
    updatedHistory.add(PriceHistory(date: DateTime.now(), price: newPrice));

    // Garder seulement les 30 dernières entrées
    if (updatedHistory.length > 30) {
      updatedHistory = updatedHistory.sublist(updatedHistory.length - 30);
    }

    return copyWith(
      price: newPrice,
      lastUpdated: DateTime.now(),
      priceHistory: updatedHistory,
    );
  }
}

class PriceHistory {
  final DateTime date;
  final double price;

  PriceHistory({required this.date, required this.price});

  factory PriceHistory.fromMap(Map<String, dynamic> map) {
    return PriceHistory(
      date: (map['date'] as Timestamp).toDate(),
      price: map['price']?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {'date': Timestamp.fromDate(date), 'price': price};
  }
}
