import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/empty_state_widget.dart';

/// 🗺️ ÉCRAN CARTE AVEC OPENSTREETMAP (GRATUIT)
/// Affiche les fournisseurs sur une vraie carte interactive
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  Position? userPosition;
  bool isLoadingPosition = true;
  String? errorMessage;
  List<SupplierMarker> suppliers = [];
  SupplierMarker? selectedSupplier;

  final MapController mapController = MapController();

  @override
  void initState() {
    super.initState();
    print('🚀 Initialisation MapScreen avec OpenStreetMap');
    _getUserLocation();
  }

  /// Récupère la position de l'utilisateur
  Future<void> _getUserLocation() async {
    print('📍 Demande de localisation...');

    try {
      setState(() {
        isLoadingPosition = true;
        errorMessage = null;
      });

      // Vérifie si le service de localisation est activé
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Service de localisation désactivé');
      }

      // Vérifie les permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Permission de localisation refusée');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Permission de localisation refusée définitivement');
      }

      // Obtient la position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      print('✅ Position obtenue: ${position.latitude}, ${position.longitude}');

      setState(() {
        userPosition = position;
        isLoadingPosition = false;
      });

      // Charge les fournisseurs
      _loadSuppliers();
    } catch (e) {
      print('❌ Erreur localisation: $e');

      // Utilise Ouagadougou par défaut
      setState(() {
        userPosition = Position(
          latitude: 12.3714,
          longitude: -1.5197,
          timestamp: DateTime.now(),
          accuracy: 0,
          altitude: 0,
          heading: 0,
          speed: 0,
          speedAccuracy: 0,
          altitudeAccuracy: 0,
          headingAccuracy: 0,
        );
        errorMessage = 'Position par défaut (Ouagadougou)';
        isLoadingPosition = false;
      });

      _loadSuppliers();
    }
  }

  /// Charge les fournisseurs
  Future<void> _loadSuppliers() async {
    print('🏪 Chargement fournisseurs...');

    if (userPosition == null) return;

    try {
      final snapshot =
          await FirebaseFirestore.instance.collection('suppliers').get();

      print('✅ ${snapshot.docs.length} fournisseurs chargés');

      final List<SupplierMarker> loadedSuppliers = [];

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final location = data['location'] as Map<String, dynamic>?;

        if (location != null) {
          final lat = location['latitude'] as double?;
          final lng = location['longitude'] as double?;

          if (lat != null && lng != null) {
            // Calcule la distance
            final distance = Geolocator.distanceBetween(
                  userPosition!.latitude,
                  userPosition!.longitude,
                  lat,
                  lng,
                ) /
                1000; // en km

            loadedSuppliers.add(SupplierMarker(
              id: doc.id,
              businessName: data['businessName'] ?? 'Sans nom',
              description: data['description'] ?? '',
              phone: data['phone'] ?? '',
              address: location['address'] ?? 'Adresse non renseignée',
              latitude: lat,
              longitude: lng,
              hasDelivery: data['hasDelivery'] ?? false,
              verified: data['verified'] ?? false,
              totalProducts: data['totalProducts'] ?? 0,
              distance: distance,
            ));
          }
        }
      }

      setState(() {
        suppliers = loadedSuppliers;
      });

      print('✅ ${suppliers.length} fournisseurs sur la carte');
    } catch (e) {
      print('❌ Erreur chargement fournisseurs: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    print('🎨 Build MapScreen');

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Carte des fournisseurs'),
        backgroundColor: const Color(0xFFFF6B35),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: () {
              if (userPosition != null) {
                mapController.move(
                  LatLng(userPosition!.latitude, userPosition!.longitude),
                  14.0,
                );
              }
            },
            tooltip: 'Ma position',
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    // État Loading
    if (isLoadingPosition) {
      return const LoadingWidget(message: 'Localisation en cours...');
    }

    // Pas de position
    if (userPosition == null) {
      return const EmptyStateWidget(
        icon: Icons.location_off,
        message: 'Position introuvable',
      );
    }

    // Carte
    return Stack(
      children: [
        // Carte OpenStreetMap
        FlutterMap(
          mapController: mapController,
          options: MapOptions(
            initialCenter: LatLng(
              userPosition!.latitude,
              userPosition!.longitude,
            ),
            initialZoom: 13.0,
            minZoom: 10.0,
            maxZoom: 18.0,
            onTap: (_, __) {
              setState(() {
                selectedSupplier = null;
              });
            },
          ),
          children: [
            // Tuiles de carte (OpenStreetMap)
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.comparateur.prix_ouaga',
              tileBuilder: _darkModeTileBuilder,
            ),

            // Marqueurs des fournisseurs
            MarkerLayer(
              markers: [
                // Position utilisateur
                Marker(
                  point: LatLng(
                    userPosition!.latitude,
                    userPosition!.longitude,
                  ),
                  width: 60,
                  height: 60,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                ),

                // Fournisseurs
                ...suppliers.map((supplier) {
                  final isSelected = selectedSupplier?.id == supplier.id;

                  return Marker(
                    point: LatLng(supplier.latitude, supplier.longitude),
                    width: isSelected ? 80 : 60,
                    height: isSelected ? 80 : 60,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedSupplier = supplier;
                        });

                        // Centre la carte sur le fournisseur
                        mapController.move(
                          LatLng(supplier.latitude, supplier.longitude),
                          15.0,
                        );
                      },
                      child: Column(
                        children: [
                          Container(
                            padding: EdgeInsets.all(isSelected ? 12 : 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF6B35),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: isSelected ? 4 : 3,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.3),
                                  blurRadius: isSelected ? 8 : 6,
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.store,
                              color: Colors.white,
                              size: isSelected ? 28 : 24,
                            ),
                          ),
                          if (isSelected)
                            Container(
                              margin: const EdgeInsets.only(top: 4),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF6B35),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                supplier.businessName.length > 10
                                    ? '${supplier.businessName.substring(0, 10)}...'
                                    : supplier.businessName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ],
        ),

        // Carte du fournisseur sélectionné
        if (selectedSupplier != null)
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: _buildSupplierCard(selectedSupplier!),
          ),

        // Légende
        Positioned(
          top: 16,
          right: 16,
          child: _buildLegend(),
        ),
      ],
    );
  }

  Widget _darkModeTileBuilder(
    BuildContext context,
    Widget tileWidget,
    TileImage tile,
  ) {
    // Optionnel : applique un filtre sombre si mode sombre
    return tileWidget;
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Vous',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: Color(0xFFFF6B35),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Fournisseurs (${suppliers.length})',
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSupplierCard(SupplierMarker supplier) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              supplier.businessName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (supplier.verified)
                            const Icon(
                              Icons.verified,
                              color: Colors.blue,
                              size: 20,
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${supplier.totalProducts} produit${supplier.totalProducts > 1 ? 's' : ''}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF6B35),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.near_me,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        supplier.distance < 1
                            ? '${(supplier.distance * 1000).toStringAsFixed(0)}m'
                            : '${supplier.distance.toStringAsFixed(1)}km',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Description
            if (supplier.description.isNotEmpty)
              Text(
                supplier.description,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            const SizedBox(height: 12),

            // Footer
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            size: 14,
                            color: Color(0xFFFF6B35),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              supplier.address,
                              style: const TextStyle(fontSize: 11),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.phone,
                            size: 14,
                            color: Color(0xFFFF6B35),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            supplier.phone,
                            style: const TextStyle(fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (supplier.hasDelivery)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.local_shipping,
                          size: 12,
                          color: Colors.green,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Livraison',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Classe pour stocker un fournisseur
class SupplierMarker {
  final String id;
  final String businessName;
  final String description;
  final String phone;
  final String address;
  final double latitude;
  final double longitude;
  final bool hasDelivery;
  final bool verified;
  final int totalProducts;
  final double distance;

  SupplierMarker({
    required this.id,
    required this.businessName,
    required this.description,
    required this.phone,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.hasDelivery,
    required this.verified,
    required this.totalProducts,
    required this.distance,
  });
}
