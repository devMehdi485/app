import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../config/constants.dart';
import '../../widgets/category_chip.dart';
import '../../models/product_model.dart';
import '../../models/supplier_product_model.dart';
import '../../models/supplier_model.dart';
import '../../providers/products_provider.dart';
import '../../services/database_service.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/price_comparison_table.dart';
import '../../utils/product_icons_helper.dart';

/// Écran détails d'un produit
/// Image + Infos + Comparaison prix fournisseurs
class ProductDetailScreen extends StatefulWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool _isLoading = true;
  ProductModel? _product;
  List<SupplierProductModel> _supplierProducts = [];
  Map<String, SupplierModel> _suppliersMap = {};
  final DatabaseService _db = DatabaseService();

  @override
  void initState() {
    super.initState();
    print('📦 ProductDetailScreen initialisé (productId: ${widget.productId})');
    _loadProductDetails();
  }

  Future<void> _loadProductDetails() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final productsProvider = Provider.of<ProductsProvider>(
        context,
        listen: false,
      );

      // Charger les détails du produit
      await productsProvider.loadProductById(widget.productId);

      // Récupérer le produit
      _product = productsProvider.allProducts.firstWhere(
        (p) => p.id == widget.productId,
        orElse: () => throw Exception('Produit non trouvé'),
      );

      print('✅ Produit chargé: ${_product!.name}');

      // Charger les prix des fournisseurs pour ce produit
      _supplierProducts = await productsProvider.getSupplierProductsByProductId(
        widget.productId,
      );

      print('✅ ${_supplierProducts.length} fournisseurs pour ce produit');

      // Charger les données complètes des fournisseurs
      print('🔥 Chargement données fournisseurs...');
      _suppliersMap = {};
      for (var supplierProduct in _supplierProducts) {
        final supplier = await _db.getSupplier(supplierProduct.supplierId);
        if (supplier != null) {
          _suppliersMap[supplierProduct.supplierId] = supplier;
          print('✅ Fournisseur chargé: ${supplier.businessName}');
        } else {
          print('⚠️ Fournisseur introuvable: ${supplierProduct.supplierId}');
        }
      }

      print('✅ ${_suppliersMap.length} fournisseurs disponibles');
    } catch (e) {
      print('❌ Erreur chargement produit: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onSupplierTap(String supplierId) {
    print('🪐 Fournisseur sélectionné: $supplierId');

    // Redirection vers la carte avec focus sur le fournisseur
    Navigator.of(context).pushNamed(
      '/consumer/map',
      arguments: {'supplierId': supplierId},
    );
  }

  void _onShowOnMap() {
    print('🗺️ Afficher sur la carte');
    Navigator.of(context).pushNamed(
      '/consumer/map',
      arguments: {'productId': widget.productId},
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: LoadingWidget(message: 'Chargement...'));
    }

    if (_product == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppTheme.textDark),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: EmptyStates.noProducts(
          onAddProduct: _loadProductDetails,
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          // AppBar avec image moderne
          _buildModernAppBar(),

          // Contenu
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Infos produit modernisées
                _buildModernProductInfo(),

                const SizedBox(height: 24),

                // Section comparaison prix
                _buildPriceComparisonSection(),

                const SizedBox(height: 100), // Espace pour bouton flottant
              ],
            ),
          ),
        ],
      ),

      // Bouton moderne "Voir sur la carte"
      floatingActionButton: _supplierProducts.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: _onShowOnMap,
              backgroundColor: AppTheme.primaryOrange,
              elevation: 4,
              icon: const Icon(Icons.map, color: Colors.white),
              label: const Text(
                'Voir sur la carte',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildModernAppBar() {
    return SliverAppBar(
      expandedHeight: 320,
      pinned: true,
      backgroundColor: Colors.white,
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppTheme.textDark),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // ✅ TOUJOURS afficher icône (pas d'image réseau)
            _buildModernImagePlaceholder(),

            // Gradient overlay pour meilleure lisibilité
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.3),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernImagePlaceholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ProductIcons.getCategoryColor(_product!.category).withOpacity(0.3),
            ProductIcons.getCategoryColor(_product!.category).withOpacity(0.1),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              ProductIcons.getIcon(_product!.name,
                  category: _product!.category),
              size: 120,
              color: Colors.white.withOpacity(0.9),
            ),
            SizedBox(height: 20),
            Text(
              ProductIcons.getEmoji(_product!.name,
                  category: _product!.category),
              style: TextStyle(fontSize: 80),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernProductInfo() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Catégorie moderne
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryOrange.withOpacity(0.15),
                  AppTheme.primaryOrange.withOpacity(0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppTheme.primaryOrange.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  AppCategories.getIcon(_product!.category),
                  size: 16,
                  color: AppTheme.primaryOrange,
                ),
                const SizedBox(width: 6),
                Text(
                  _product!.category,
                  style: const TextStyle(
                    color: AppTheme.primaryOrange,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Nom produit
          Text(
            _product!.name,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDark,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),

          // Unité avec icône
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.balance_outlined,
                  size: 18,
                  color: AppTheme.textLight,
                ),
                const SizedBox(width: 8),
                Text(
                  'Vendu au ${_product!.unit}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textLight,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Stats modernes
          Row(
            children: [
              _buildModernStatChip(
                Icons.store_outlined,
                '${_supplierProducts.length}',
                'fournisseurs',
                AppTheme.primaryOrange,
              ),
              const SizedBox(width: 12),
              if (_supplierProducts.isNotEmpty)
                _buildModernStatChip(
                  Icons.sell_outlined,
                  '${_getMinPrice()} FCFA',
                  'minimum',
                  AppTheme.successGreen,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModernStatChip(
    IconData icon,
    String value,
    String label,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: color.withOpacity(0.2),
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: color.withOpacity(0.7),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceComparisonSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryOrange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.compare_arrows,
                  color: AppTheme.primaryOrange,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Comparaison des prix',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (_supplierProducts.isEmpty)
            const EmptyStateWidget(
              icon: Icons.store_outlined,
              message: 'Aucun fournisseur',
              subtitle: 'Ce produit n\'est pas encore disponible',
            )
          else
            PriceComparisonTable(
              pricesData: _supplierProducts
                  .where((sp) => _suppliersMap.containsKey(sp.supplierId))
                  .map((sp) => {
                        'supplier': _suppliersMap[sp.supplierId],
                        'price': sp,
                        'stock': sp.stock,
                        'distance': null,
                      })
                  .toList(),
              onSupplierTap: _onSupplierTap,
            ),
        ],
      ),
    );
  }

  String _getMinPrice() {
    if (_supplierProducts.isEmpty) return '0';

    final prices = _supplierProducts.map((sp) => sp.price).toList();
    prices.sort();
    return AppConstants.formatPrice(prices.first);
  }
}
