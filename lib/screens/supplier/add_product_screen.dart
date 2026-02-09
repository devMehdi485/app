import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/empty_state_widget.dart';
import '../../utils/product_icons_helper.dart';

/// ➕ AJOUT PRODUIT
/// Permet au fournisseur d'ajouter un produit depuis le catalogue global
class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  // Controllers
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  // État
  String? selectedProductId;
  String? selectedProductName;
  String? selectedProductUnit;
  String? selectedProductImage;
  bool isActive = true;
  bool isLoading = false;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    print('🚀 Initialisation AddProductScreen');
  }

  @override
  void dispose() {
    _priceController.dispose();
    _stockController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print('🎨 Build AddProductScreen');

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Ajouter un produit'),
        backgroundColor: const Color(0xFFFF6B35),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Barre de recherche
          _buildSearchBar(),

          // Liste produits OU formulaire
          Expanded(
            child: selectedProductId == null
                ? _buildProductCatalog()
                : _buildProductForm(),
          ),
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
          hintText: 'Rechercher dans le catalogue...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    setState(() {
                      _searchController.clear();
                      searchQuery = '';
                    });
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
          print('🔍 Recherche catalogue: $searchQuery');
        },
      ),
    );
  }

  Widget _buildProductCatalog() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('products')
          .orderBy('name')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          print('❌ Erreur stream products: ${snapshot.error}');
          return EmptyStateWidget(
            icon: Icons.error,
            message: 'Erreur de chargement',
            subtitle: snapshot.error.toString(),
          );
        }

        if (!snapshot.hasData) {
          return const LoadingWidget(message: 'Chargement catalogue...');
        }

        var products = snapshot.data!.docs;
        print('📦 ${products.length} produits dans le catalogue');

        // Filtre par recherche
        if (searchQuery.isNotEmpty) {
          products = products.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final name = (data['name'] ?? '').toString().toLowerCase();
            return name.contains(searchQuery);
          }).toList();
          print('📦 ${products.length} produits après recherche');
        }

        if (products.isEmpty) {
          return EmptyStateWidget(
            icon: searchQuery.isNotEmpty ? Icons.search_off : Icons.inventory_2,
            message: searchQuery.isNotEmpty
                ? 'Aucun produit trouvé'
                : 'Catalogue vide',
            subtitle: searchQuery.isNotEmpty
                ? 'Essayez un autre terme de recherche'
                : 'Aucun produit disponible pour le moment',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final data = products[index].data() as Map<String, dynamic>;
            final productId = products[index].id;

            return _buildProductCatalogCard(
              productId: productId,
              name: data['name'] ?? 'Sans nom',
              category: data['category'] ?? 'Non classé',
              unit: data['unit'] ?? 'unité',
            );
          },
        );
      },
    );
  }

  Widget _buildProductCatalogCard({
    required String productId,
    required String name,
    required String category,
    required String unit,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: InkWell(
        onTap: () {
          setState(() {
            selectedProductId = productId;
            selectedProductName = name;
            selectedProductUnit = unit;
            selectedProductImage = null; // Pas d'image URL, on utilise les icônes
          });
          print('✅ Produit sélectionné: $name (ID: $productId)');
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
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
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      ProductIcons.getIcon(name, category: category),
                      size: 24,
                      color: ProductIcons.getCategoryColor(category),
                    ),
                    Text(
                      ProductIcons.getEmoji(name, category: category),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),

              // Infos
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      category,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF6B35).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Unité: $unit',
                        style: const TextStyle(
                          color: Color(0xFFFF6B35),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Icône
              const Icon(Icons.add_circle, color: Color(0xFFFF6B35), size: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Produit sélectionné
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Image
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                      image: selectedProductImage != null
                          ? DecorationImage(
                              image: NetworkImage(selectedProductImage!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: selectedProductImage == null
                        ? const Icon(Icons.image, color: Colors.grey, size: 32)
                        : null,
                  ),
                  const SizedBox(width: 16),

                  // Infos
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedProductName ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Unité: ${selectedProductUnit ?? ''}',
                          style: const TextStyle(
                            color: Color(0xFFFF6B35),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Bouton changer
                  IconButton(
                    onPressed: () {
                      setState(() {
                        selectedProductId = null;
                        selectedProductName = null;
                        selectedProductUnit = null;
                        selectedProductImage = null;
                        _priceController.clear();
                        _stockController.clear();
                      });
                      print('🔄 Changement de produit');
                    },
                    icon: const Icon(Icons.edit),
                    color: const Color(0xFFFF6B35),
                    tooltip: 'Changer de produit',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Formulaire prix et stock
          const Text(
            'Prix et disponibilité',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Prix
          CustomTextField(
            controller: _priceController,
            label: 'Prix (FCFA)',
            hint: 'Ex: 1000',
            prefixIcon: Icons.attach_money,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 16),

          // Stock
          CustomTextField(
            controller: _stockController,
            label: 'Stock disponible',
            hint: 'Ex: 50',
            prefixIcon: Icons.inventory,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 24),

          // Disponibilité
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: SwitchListTile(
              title: const Text(
                'Produit actif',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                isActive ? 'Visible par les clients' : 'Masqué aux clients',
                style: TextStyle(
                  fontSize: 12,
                  color: isActive ? Colors.green : Colors.grey,
                ),
              ),
              value: isActive,
              activeThumbColor: const Color(0xFFFF6B35),
              onChanged: (value) {
                setState(() {
                  isActive = value;
                });
                print('🔄 Statut actif: $value');
              },
            ),
          ),
          const SizedBox(height: 32),

          // Bouton valider
          CustomButton(
            text: 'Ajouter le produit',
            onPressed: isLoading ? null : _addProduct,
            isLoading: isLoading,
          ),
        ],
      ),
    );
  }

  Future<void> _addProduct() async {
    print('💾 Tentative ajout produit...');

    // Validation
    if (_priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez entrer un prix'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_stockController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez entrer un stock'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      setState(() {
        isLoading = true;
      });

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userId = authProvider.currentUser?.uid;

      if (userId == null) {
        throw Exception('Utilisateur non connecté');
      }

      // Récupère le profil fournisseur
      final supplierDoc = await FirebaseFirestore.instance
          .collection('suppliers')
          .where('userId', isEqualTo: userId)
          .limit(1)
          .get();

      if (supplierDoc.docs.isEmpty) {
        throw Exception('Profil fournisseur introuvable');
      }

      final supplierId = supplierDoc.docs.first.id;
      print('🏪 Supplier ID: $supplierId');

      // Vérifie si le produit n'existe pas déjà
      final existingProduct = await FirebaseFirestore.instance
          .collection('supplier_products')
          .where('supplierId', isEqualTo: supplierId)
          .where('productId', isEqualTo: selectedProductId)
          .limit(1)
          .get();

      if (existingProduct.docs.isNotEmpty) {
        throw Exception('Vous avez déjà ajouté ce produit');
      }

      final price = double.parse(_priceController.text);
      final stock = int.parse(_stockController.text);

      // Ajoute le produit
      final docId = '${supplierId}_$selectedProductId';
      await FirebaseFirestore.instance
          .collection('supplier_products')
          .doc(docId)
          .set({
        'supplierId': supplierId,
        'productId': selectedProductId,
        'price': price,
        'stock': stock,
        'isActive': isActive,
        'lastUpdated': FieldValue.serverTimestamp(),
        'priceHistory': [
          {'date': FieldValue.serverTimestamp(), 'price': price},
        ],
      });

      print('✅ Produit ajouté: $docId');

      // Met à jour le compteur de produits
      await FirebaseFirestore.instance
          .collection('suppliers')
          .doc(supplierId)
          .update({'totalProducts': FieldValue.increment(1)});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Produit ajouté avec succès !'),
            backgroundColor: Colors.green,
          ),
        );

        // Retour à la liste
        Navigator.pop(context);
      }
    } catch (e) {
      print('❌ Erreur ajout produit: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }
}
