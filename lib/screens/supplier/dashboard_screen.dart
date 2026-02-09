import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/empty_state_widget.dart';
import '../../utils/helpers.dart';
import '../../utils/product_icons_helper.dart';
import 'products_list_screen.dart';
import 'notifications_screen.dart';
import 'supplier_profile_screen.dart';

/// 📊 DASHBOARD FOURNISSEUR
/// Affiche les stats et produits récents du fournisseur
class SupplierDashboardScreen extends StatefulWidget {
  const SupplierDashboardScreen({super.key});

  @override
  State<SupplierDashboardScreen> createState() =>
      _SupplierDashboardScreenState();
}

class _SupplierDashboardScreenState extends State<SupplierDashboardScreen> {
  // Stats du fournisseur
  int totalProducts = 0;
  int activeProducts = 0;
  int totalViews = 0;
  double averagePrice = 0;

  bool isLoading = true;
  String? errorMessage;

  // Navigation
  int _selectedIndex = 0;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    print('🚀 Initialisation SupplierDashboardScreen');
    _pageController = PageController();
    _loadDashboardData();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboardData() async {
    print('📊 Chargement données dashboard...');

    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userId = authProvider.currentUser?.uid;

      if (userId == null) {
        throw Exception('Utilisateur non connecté');
      }

      print('👤 User ID: $userId');

      // Récupère le profil fournisseur
      final supplierDoc = await FirebaseFirestore.instance
          .collection('suppliers')
          .where('userId', isEqualTo: userId)
          .limit(1)
          .get();

      if (supplierDoc.docs.isEmpty) {
        throw Exception('Profil fournisseur introuvable');
      }

      final supplierData = supplierDoc.docs.first.data();
      final supplierId = supplierDoc.docs.first.id;
      print('🏪 Supplier ID: $supplierId');

      // Récupère les produits du fournisseur
      final productsSnapshot = await FirebaseFirestore.instance
          .collection('supplier_products')
          .where('supplierId', isEqualTo: supplierId)
          .get();

      print('📦 ${productsSnapshot.docs.length} produits trouvés');

      // Calcule les stats
      int active = 0;
      double totalPrice = 0;
      int priceCount = 0;

      for (var doc in productsSnapshot.docs) {
        final data = doc.data();
        if (data['isActive'] == true) {
          active++;
        }
        if (data['price'] != null) {
          totalPrice += (data['price'] as num).toDouble();
          priceCount++;
        }
      }

      setState(() {
        totalProducts = productsSnapshot.docs.length;
        activeProducts = active;
        totalViews = supplierData['totalViews'] ?? 0;
        averagePrice = priceCount > 0 ? totalPrice / priceCount : 0;
        isLoading = false;
      });

      print(
        '✅ Stats chargées: $totalProducts produits, $activeProducts actifs',
      );
    } catch (e) {
      print('❌ Erreur chargement dashboard: $e');
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    print('🎨 Build SupplierDashboardScreen');

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Dashboard Fournisseur'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDashboardData,
            tooltip: 'Actualiser',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              final authProvider =
                  Provider.of<AuthProvider>(context, listen: false);
              authProvider.signOut();
              Navigator.of(context).pushReplacementNamed('/role-selection');
            },
            tooltip: 'Déconnexion',
          ),
        ],
      ),
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() => _selectedIndex = index);
        },
        children: [
          // Page 0: Dashboard Stats
          _buildBody(),
          // Page 1: Mes Produits
          const ProductsListScreen(),
          // Page 2: Notifications
          const NotificationsScreen(),
          // Page 3: Profil
          const SupplierProfileScreen(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          print('➕ Bouton Ajouter produit');
          Navigator.pushNamed(context, '/supplier-add-product');
        },
        backgroundColor: Colors.green.shade700,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Ajouter produit',
          style: TextStyle(color: Colors.white),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.green.shade700,
        unselectedItemColor: Colors.grey.shade400,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
          _pageController.animateToPage(
            index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2),
            label: 'Mes Produits',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Notifications',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    // État Loading
    if (isLoading) {
      return const LoadingWidget(message: 'Chargement des statistiques...');
    }

    // État Error
    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Erreur', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadDashboardData,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B35),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    // État Success
    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      color: const Color(0xFFFF6B35),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Carte de bienvenue
            _buildWelcomeCard(),
            const SizedBox(height: 16),

            // Grille de statistiques
            _buildStatsGrid(),
            const SizedBox(height: 24),

            // Section produits récents
            _buildRecentProductsSection(),
            const SizedBox(height: 80), // Espace pour FAB
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    final authProvider = Provider.of<AuthProvider>(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade700, Colors.green.shade500],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.green.shade700.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🏪 Bienvenue Fournisseur,',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(
            authProvider.currentUser?.name ?? 'Fournisseur',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Gérez vos produits et suivez vos performances',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard(
          icon: Icons.inventory_2,
          title: 'Total produits',
          value: totalProducts.toString(),
          color: Colors.blue,
        ),
        _buildStatCard(
          icon: Icons.check_circle,
          title: 'Produits actifs',
          value: activeProducts.toString(),
          color: Colors.green,
        ),
        _buildStatCard(
          icon: Icons.visibility,
          title: 'Vues totales',
          value: totalViews.toString(),
          color: Colors.purple,
        ),
        _buildStatCard(
          icon: Icons.attach_money,
          title: 'Prix moyen',
          value: '${averagePrice.toStringAsFixed(0)} F',
          color: Colors.green.shade700,
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 32),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentProductsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Produits récents',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () {
                print('📋 Navigation vers liste produits');
                Navigator.pushNamed(context, '/supplier-products');
              },
              child: const Text(
                'Voir tout',
                style: TextStyle(color: Color(0xFFFF6B35)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildRecentProductsList(),
      ],
    );
  }

  Widget _buildRecentProductsList() {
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

        if (!supplierSnapshot.hasData || supplierSnapshot.data!.docs.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.store,
            message: 'Profil fournisseur introuvable',
          );
        }

        final supplierId = supplierSnapshot.data!.docs.first.id;

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('supplier_products')
              .where('supplierId', isEqualTo: supplierId)
              // TODO: Décommenter après création de l'index Firestore
              // .orderBy('lastUpdated', descending: true)
              .limit(5)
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
              return const LoadingWidget(message: 'Chargement...');
            }

            final products = productsSnapshot.data!.docs;

            if (products.isEmpty) {
              return const EmptyStateWidget(
                icon: Icons.inventory_2,
                message: 'Aucun produit encore',
                subtitle: 'Appuyez sur + pour ajouter votre premier produit',
              );
            }

            print('📦 ${products.length} produits récents affichés');

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final productData =
                    products[index].data() as Map<String, dynamic>;
                final productId = productData['productId'];

                return FutureBuilder<DocumentSnapshot>(
                  future: FirebaseFirestore.instance
                      .collection('products')
                      .doc(productId)
                      .get(),
                  builder: (context, productSnapshot) {
                    if (!productSnapshot.hasData) {
                      return const SizedBox.shrink();
                    }

                    final product =
                        productSnapshot.data!.data() as Map<String, dynamic>?;
                    if (product == null) return const SizedBox.shrink();

                    return _buildRecentProductCard(
                      productName: product['name'] ?? 'Sans nom',
                      category: product['category'] ?? 'Autres',
                      price: productData['price']?.toDouble() ?? 0,
                      stock: productData['stock'] ?? 0,
                      isActive: productData['isActive'] ?? false,
                      onTap: () {
                        print('✏️ Édition produit: ${products[index].id}');
                        Navigator.pushNamed(
                          context,
                          '/supplier-edit-product',
                          arguments: products[index].id,
                        );
                      },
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

  Widget _buildRecentProductCard({
    required String productName,
    required String category,
    required double price,
    required int stock,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Image produit avec icône et emoji
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      ProductIcons.getCategoryColor(category).withOpacity(0.2),
                      ProductIcons.getCategoryColor(category).withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      ProductIcons.getIcon(productName, category: category),
                      size: 24,
                      color: ProductIcons.getCategoryColor(category),
                    ),
                    Text(
                      ProductIcons.getEmoji(productName, category: category),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Infos produit
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      productName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${price.toStringAsFixed(0)} FCFA',
                      style: const TextStyle(
                        color: Color(0xFFFF6B35),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Stock: $stock',
                      style: TextStyle(
                        color: stock > 0 ? Colors.grey : Colors.red,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              // Badge statut
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isActive
                      ? Colors.green.withOpacity(0.1)
                      : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isActive ? 'Actif' : 'Inactif',
                  style: TextStyle(
                    color: isActive ? Colors.green : Colors.grey,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
