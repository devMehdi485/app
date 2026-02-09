import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/empty_state_widget.dart';
import '../../utils/product_icons_helper.dart';

/// 📦 LISTE PRODUITS FOURNISSEUR
/// Affiche tous les produits du fournisseur avec options de tri et filtrage
class ProductsListScreen extends StatefulWidget {
  const ProductsListScreen({super.key});

  @override
  State<ProductsListScreen> createState() => _ProductsListScreenState();
}

class _ProductsListScreenState extends State<ProductsListScreen> {
  // Filtres
  String selectedFilter = 'all'; // all, active, inactive, low_stock
  String searchQuery = '';

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    print('🚀 Initialisation ProductsListScreen');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print('🎨 Build ProductsListScreen');

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Mes produits'),
        backgroundColor: const Color(0xFFFF6B35),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              print('➕ Navigation vers ajout produit');
              Navigator.pushNamed(context, '/supplier-add-product');
            },
            tooltip: 'Ajouter un produit',
          ),
        ],
      ),
      body: Column(
        children: [
          // Barre de recherche
          _buildSearchBar(),

          // Filtres
          _buildFilters(),

          // Liste produits
          Expanded(child: _buildProductsList()),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: const Color(0xFFFF6B35),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Rechercher un produit...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    setState(() {
                      _searchController.clear();
                      searchQuery = '';
                    });
                    print('🔍 Recherche effacée');
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (value) {
          setState(() {
            searchQuery = value.toLowerCase();
          });
          print('🔍 Recherche: $searchQuery');
        },
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFilterChip(
              label: 'Tous',
              value: 'all',
              icon: Icons.grid_view,
            ),
            const SizedBox(width: 8),
            _buildFilterChip(
              label: 'Actifs',
              value: 'active',
              icon: Icons.check_circle,
            ),
            const SizedBox(width: 8),
            _buildFilterChip(
              label: 'Inactifs',
              value: 'inactive',
              icon: Icons.cancel,
            ),
            const SizedBox(width: 8),
            _buildFilterChip(
              label: 'Stock faible',
              value: 'low_stock',
              icon: Icons.warning,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required String value,
    required IconData icon,
  }) {
    final isSelected = selectedFilter == value;

    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: isSelected ? Colors.white : const Color(0xFFFF6B35),
          ),
          const SizedBox(width: 4),
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          selectedFilter = value;
        });
        print('🔽 Filtre sélectionné: $value');
      },
      backgroundColor: Colors.white,
      selectedColor: const Color(0xFFFF6B35),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : const Color(0xFFFF6B35),
        fontWeight: FontWeight.w600,
      ),
      elevation: 2,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }

  Widget _buildProductsList() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.currentUser?.uid;

    if (userId == null) {
      return const EmptyStateWidget(
        icon: Icons.error,
        message: 'Utilisateur non connecté',
      );
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('suppliers')
          .where('userId', isEqualTo: userId)
          .limit(1)
          .snapshots(),
      builder: (context, supplierSnapshot) {
        if (supplierSnapshot.hasError) {
          print('❌ Erreur stream supplier: ${supplierSnapshot.error}');
          return EmptyStateWidget(
            icon: Icons.error,
            message: 'Erreur de chargement',
            subtitle: supplierSnapshot.error.toString(),
          );
        }

        if (!supplierSnapshot.hasData) {
          return const LoadingWidget(message: 'Chargement...');
        }

        if (supplierSnapshot.data!.docs.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.store,
            message: 'Profil fournisseur introuvable',
          );
        }

        final supplierId = supplierSnapshot.data!.docs.first.id;
        print('🏪 Supplier ID: $supplierId');

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('supplier_products')
              .where('supplierId', isEqualTo: supplierId)
              .snapshots(),
          builder: (context, productsSnapshot) {
            if (productsSnapshot.hasError) {
              print('❌ Erreur stream products: ${productsSnapshot.error}');
              return EmptyStateWidget(
                icon: Icons.error,
                message: 'Erreur de chargement des produits',
                subtitle: productsSnapshot.error.toString(),
              );
            }

            if (!productsSnapshot.hasData) {
              return const LoadingWidget(message: 'Chargement produits...');
            }

            var products = productsSnapshot.data!.docs;
            print('📦 ${products.length} produits chargés');

            // Applique les filtres
            products = _applyFilters(products);
            print('📦 ${products.length} produits après filtrage');

            if (products.isEmpty) {
              return EmptyStateWidget(
                icon: selectedFilter == 'all' && searchQuery.isEmpty
                    ? Icons.inventory_2
                    : Icons.search_off,
                message: selectedFilter == 'all' && searchQuery.isEmpty
                    ? 'Aucun produit encore'
                    : 'Aucun résultat',
                subtitle: selectedFilter == 'all' && searchQuery.isEmpty
                    ? 'Appuyez sur + pour ajouter votre premier produit'
                    : 'Essayez de modifier vos filtres',
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final supplierProductData =
                    products[index].data() as Map<String, dynamic>;
                final productId = supplierProductData['productId'];
                final documentId = products[index].id;

                return FutureBuilder<DocumentSnapshot>(
                  future: FirebaseFirestore.instance
                      .collection('products')
                      .doc(productId)
                      .get(),
                  builder: (context, productSnapshot) {
                    if (!productSnapshot.hasData) {
                      return const SizedBox(height: 100);
                    }

                    final product =
                        productSnapshot.data!.data() as Map<String, dynamic>?;
                    if (product == null) {
                      print('⚠️ Produit $productId introuvable');
                      return const SizedBox.shrink();
                    }

                    return _buildProductCard(
                      documentId: documentId,
                      productName: product['name'] ?? 'Sans nom',
                      category: product['category'] ?? 'Non classé',
                      unit: product['unit'] ?? '',
                      price: supplierProductData['price']?.toDouble() ?? 0,
                      stock: supplierProductData['stock'] ?? 0,
                      isActive: supplierProductData['isActive'] ?? false,
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  List<QueryDocumentSnapshot> _applyFilters(
    List<QueryDocumentSnapshot> products,
  ) {
    return products.where((doc) {
      final data = doc.data() as Map<String, dynamic>;

      // Filtre par statut
      if (selectedFilter == 'active' && data['isActive'] != true) {
        return false;
      }
      if (selectedFilter == 'inactive' && data['isActive'] == true) {
        return false;
      }
      if (selectedFilter == 'low_stock' && (data['stock'] ?? 0) > 10) {
        return false;
      }

      // Filtre par recherche (on check dans le nom du produit)
      if (searchQuery.isNotEmpty) {
        // On doit récupérer le nom du produit depuis la collection products
        // Pour l'instant on skip ce filtre car c'est async
        // Dans une vraie app, on utiliserait un index ou une recherche plus avancée
      }

      return true;
    }).toList();
  }

  Widget _buildProductCard({
    required String documentId,
    required String productName,
    required String category,
    required String unit,
    required double price,
    required int stock,
    required bool isActive,
  }) {
    final stockColor = stock == 0
        ? Colors.red
        : stock <= 10
            ? Colors.orange
            : Colors.green;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: InkWell(
        onTap: () {
          print('✏️ Édition produit: $documentId');
          Navigator.pushNamed(
            context,
            '/supplier-edit-product',
            arguments: documentId,
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Image produit avec icône et emoji
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      ProductIcons.getCategoryColor(category).withOpacity(0.2),
                      ProductIcons.getCategoryColor(category).withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      ProductIcons.getIcon(productName, category: category),
                      size: 32,
                      color: ProductIcons.getCategoryColor(category),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ProductIcons.getEmoji(productName, category: category),
                      style: const TextStyle(fontSize: 18),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),

              // Infos produit
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nom + badge statut
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            productName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isActive
                                ? Colors.green.withOpacity(0.1)
                                : Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isActive ? 'Actif' : 'Inactif',
                            style: TextStyle(
                              color: isActive ? Colors.green : Colors.grey,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Catégorie
                    Text(
                      category,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 8),

                    // Prix et stock
                    Row(
                      children: [
                        // Prix
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF6B35).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${price.toStringAsFixed(0)} F/$unit',
                            style: const TextStyle(
                              color: Color(0xFFFF6B35),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Stock
                        Row(
                          children: [
                            Icon(Icons.inventory, size: 16, color: stockColor),
                            const SizedBox(width: 4),
                            Text(
                              'Stock: $stock',
                              style: TextStyle(
                                color: stockColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Icône édition
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
