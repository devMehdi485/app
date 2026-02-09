import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String role; // ⚠️ Deprecated: use currentRole instead
  final String currentRole; // Role actif (consumer ou supplier)
  final List<String> roles; // ✨ NOUVEAU: Tous les rôles de l'utilisateur
  final String name;
  final String phone;
  final DateTime createdAt;
  final UserLocation? location;
  final bool profileCompleted;

  UserModel({
    required this.uid,
    required this.email,
    required this.role,
    required this.currentRole,
    required this.roles,
    required this.name,
    required this.phone,
    required this.createdAt,
    this.location,
    this.profileCompleted = false,
  });

  // ✨ Helper: Vérifier si l'utilisateur a un rôle spécifique
  bool hasRole(String roleToCheck) {
    return roles.contains(roleToCheck);
  }

  // ✨ Helper: Vérifier si l'utilisateur a les deux rôles
  bool hasDualRoles() {
    return roles.contains('consumer') && roles.contains('supplier');
  }

  // ✨ Helper: Obtenir l'autre rôle (pour switch)
  String? getOtherRole() {
    if (!hasDualRoles()) return null;
    return currentRole == 'consumer' ? 'supplier' : 'consumer';
  }

  // Depuis Firestore
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    // Support ancien format (role) et nouveau format (roles + currentRole)
    List<String> rolesList = [];
    String activeRole = 'consumer';

    if (data.containsKey('roles')) {
      // Nouveau format
      rolesList = List<String>.from(data['roles'] ?? ['consumer']);
      activeRole = data['currentRole'] ?? rolesList.first;
    } else if (data.containsKey('role')) {
      // Ancien format (migration automatique)
      rolesList = [data['role'] ?? 'consumer'];
      activeRole = data['role'] ?? 'consumer';
    }

    return UserModel(
      uid: doc.id,
      email: data['email'] ?? '',
      role: activeRole, // Pour compatibilité
      currentRole: activeRole,
      roles: rolesList,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      location: data['location'] != null
          ? UserLocation.fromMap(data['location'])
          : null,
      profileCompleted: data['profileCompleted'] ?? false,
    );
  }

  // Vers Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'role': role, // Pour compatibilité
      'currentRole': currentRole,
      'roles': roles,
      'name': name,
      'phone': phone,
      'createdAt': Timestamp.fromDate(createdAt),
      'location': location?.toMap(),
      'profileCompleted': profileCompleted,
    };
  }

  // Copie avec modifications
  UserModel copyWith({
    String? uid,
    String? email,
    String? role,
    String? currentRole,
    List<String>? roles,
    String? name,
    String? phone,
    DateTime? createdAt,
    UserLocation? location,
    bool? profileCompleted,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      role: role ?? this.role,
      currentRole: currentRole ?? this.currentRole,
      roles: roles ?? this.roles,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
      location: location ?? this.location,
      profileCompleted: profileCompleted ?? this.profileCompleted,
    );
  }
}

class UserLocation {
  final double latitude;
  final double longitude;
  final String address;

  UserLocation({
    required this.latitude,
    required this.longitude,
    required this.address,
  });

  factory UserLocation.fromMap(Map<String, dynamic> map) {
    return UserLocation(
      latitude: map['latitude']?.toDouble() ?? 0.0,
      longitude: map['longitude']?.toDouble() ?? 0.0,
      address: map['address'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'latitude': latitude, 'longitude': longitude, 'address': address};
  }
}
