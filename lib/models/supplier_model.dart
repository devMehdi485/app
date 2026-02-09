import 'package:cloud_firestore/cloud_firestore.dart';

class SupplierModel {
  final String id;
  final String userId;
  final String businessName;
  final String description;
  final String? registrationNumber;
  final SupplierLocation location;
  final String phone;
  final bool hasDelivery;
  final bool verified;
  final String? photoUrl;
  final int minimumStock;
  final int totalProducts;
  final int totalViews;
  final DateTime createdAt;

  SupplierModel({
    required this.id,
    required this.userId,
    required this.businessName,
    required this.description,
    this.registrationNumber,
    required this.location,
    required this.phone,
    required this.hasDelivery,
    required this.verified,
    this.photoUrl,
    required this.minimumStock,
    this.totalProducts = 0,
    this.totalViews = 0,
    required this.createdAt,
  });

  // Depuis Firestore
  factory SupplierModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return SupplierModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      businessName: data['businessName'] ?? '',
      description: data['description'] ?? '',
      registrationNumber: data['registrationNumber'],
      location: SupplierLocation.fromMap(data['location']),
      phone: data['phone'] ?? '',
      hasDelivery: data['hasDelivery'] ?? false,
      verified: data['verified'] ?? false,
      photoUrl: data['photoUrl'],
      minimumStock: data['minimumStock'] ?? 50,
      totalProducts: data['totalProducts'] ?? 0,
      totalViews: data['totalViews'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  // Vers Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'businessName': businessName,
      'description': description,
      'registrationNumber': registrationNumber,
      'location': location.toMap(),
      'phone': phone,
      'hasDelivery': hasDelivery,
      'verified': verified,
      'photoUrl': photoUrl,
      'minimumStock': minimumStock,
      'totalProducts': totalProducts,
      'totalViews': totalViews,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Copie avec modifications
  SupplierModel copyWith({
    String? id,
    String? userId,
    String? businessName,
    String? description,
    String? registrationNumber,
    SupplierLocation? location,
    String? phone,
    bool? hasDelivery,
    bool? verified,
    String? photoUrl,
    int? minimumStock,
    int? totalProducts,
    int? totalViews,
    DateTime? createdAt,
  }) {
    return SupplierModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      businessName: businessName ?? this.businessName,
      description: description ?? this.description,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      location: location ?? this.location,
      phone: phone ?? this.phone,
      hasDelivery: hasDelivery ?? this.hasDelivery,
      verified: verified ?? this.verified,
      photoUrl: photoUrl ?? this.photoUrl,
      minimumStock: minimumStock ?? this.minimumStock,
      totalProducts: totalProducts ?? this.totalProducts,
      totalViews: totalViews ?? this.totalViews,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class SupplierLocation {
  final double latitude;
  final double longitude;
  final String address;

  SupplierLocation({
    required this.latitude,
    required this.longitude,
    required this.address,
  });

  factory SupplierLocation.fromMap(Map<String, dynamic> map) {
    return SupplierLocation(
      latitude: map['latitude']?.toDouble() ?? 0.0,
      longitude: map['longitude']?.toDouble() ?? 0.0,
      address: map['address'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'latitude': latitude, 'longitude': longitude, 'address': address};
  }
}
