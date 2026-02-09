import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/loading_widget.dart';

/// ✏️ ÉDITION PRODUIT
/// Permet de modifier le prix, stock et statut d'un produit existant
class EditProductScreen extends StatefulWidget {
  const EditProductScreen({super.key});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  // Controllers
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();

  // État
  String? documentId;
  Map<String, dynamic>? supplierProductData;
  Map<String, dynamic>? productData;
  bool isActive = true;
  bool isLoading = true;
  bool isSaving = false;
  String? errorMessage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Récupère l'ID du document passé en argument
    if (documentId == null) {
      documentId = ModalRoute.of(context)?.settings.arguments as String?;
      print('🆔 Document ID reçu: $documentId');

      if (documentId != null) {
        _loadProductData();
      }
    }
  }

  @override
  void dispose() {
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  /// Charge les données du produit
  Future<void> _loadProductData() async {
    print('📥 Chargement données produit: $documentId');

    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      // Récupère le supplier_product
      final supplierProductDoc = await FirebaseFirestore.instance
          .collection('supplier_products')
          .doc(documentId)
          .get();

      if (!supplierProductDoc.exists) {
        throw Exception('Produit introuvable');
      }

      supplierProductData = supplierProductDoc.data();
      print('📦 Supplier product chargé');

      // Récupère les infos du produit global
      final productId = supplierProductData!['productId'];
      final productDoc = await FirebaseFirestore.instance
          .collection('products')
          .doc(productId)
          .get();

      if (!productDoc.exists) {
        throw Exception('Informations produit introuvables');
      }

      productData = productDoc.data();
      print('📦 Product global chargé: ${productData!['name']}');

      // Remplit les champs
      _priceController.text = supplierProductData!['price'].toString();
      _stockController.text = supplierProductData!['stock'].toString();
      isActive = supplierProductData!['isActive'] ?? true;

      setState(() {
        isLoading = false;
      });

      print('✅ Données chargées avec succès');
    } catch (e) {
      print('❌ Erreur chargement produit: $e');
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
    print('🎨 Build EditProductScreen');

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Modifier le produit'),
        backgroundColor: const Color(0xFFFF6B35),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _showDeleteDialog(),
            tooltip: 'Supprimer',
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    // État Loading
    if (isLoading) {
      return const LoadingWidget(message: 'Chargement du produit...');
    }

    // État Error
    if (errorMessage != null ||
        productData == null ||
        supplierProductData == null) {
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
                errorMessage ?? 'Données introuvables',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Retour'),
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Carte produit
          _buildProductCard(),
          const SizedBox(height: 24),

          // Formulaire
          _buildForm(),
          const SizedBox(height: 24),

          // Historique des prix
          _buildPriceHistory(),
          const SizedBox(height: 32),

          // Bouton sauvegarder
          CustomButton(
            text: 'Enregistrer les modifications',
            onPressed: isSaving ? null : _saveChanges,
            isLoading: isSaving,
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                image: productData!['imageUrl'] != null
                    ? DecorationImage(
                        image: NetworkImage(productData!['imageUrl']),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: productData!['imageUrl'] == null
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
                    productData!['name'] ?? 'Sans nom',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    productData!['category'] ?? 'Non classé',
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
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
                      'Unité: ${productData!['unit'] ?? ''}',
                      style: const TextStyle(
                        color: Color(0xFFFF6B35),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
        const SizedBox(height: 16),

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
      ],
    );
  }

  Widget _buildPriceHistory() {
    final priceHistory = supplierProductData!['priceHistory'] as List?;

    if (priceHistory == null || priceHistory.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Historique des prix',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: priceHistory.reversed.take(5).map((entry) {
                final price = entry['price'] ?? 0;
                final date = (entry['date'] as Timestamp?)?.toDate();

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        date != null
                            ? '${date.day}/${date.month}/${date.year}'
                            : 'Date inconnue',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      Text(
                        '$price FCFA',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFFF6B35),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _saveChanges() async {
    print('💾 Sauvegarde des modifications...');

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
        isSaving = true;
      });

      final newPrice = double.parse(_priceController.text);
      final oldPrice = supplierProductData!['price']?.toDouble() ?? 0;
      final newStock = int.parse(_stockController.text);

      // Prépare les données à mettre à jour
      final updateData = {
        'price': newPrice,
        'stock': newStock,
        'isActive': isActive,
        'lastUpdated': FieldValue.serverTimestamp(),
      };

      // Ajoute à l'historique si le prix a changé
      if (newPrice != oldPrice) {
        updateData['priceHistory'] = FieldValue.arrayUnion([
          {'date': FieldValue.serverTimestamp(), 'price': newPrice},
        ]);
        print('📊 Nouveau prix ajouté à l\'historique: $newPrice FCFA');
      }

      // Met à jour le document
      await FirebaseFirestore.instance
          .collection('supplier_products')
          .doc(documentId)
          .update(updateData);

      print('✅ Modifications enregistrées');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Modifications enregistrées !'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context);
      }
    } catch (e) {
      print('❌ Erreur sauvegarde: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le produit ?'),
        content: const Text(
          'Cette action est irréversible. Le produit sera retiré de votre catalogue.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteProduct();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteProduct() async {
    print('🗑️ Suppression du produit...');

    try {
      // Supprime le document
      await FirebaseFirestore.instance
          .collection('supplier_products')
          .doc(documentId)
          .delete();

      print('✅ Produit supprimé');

      // Met à jour le compteur
      final supplierId = supplierProductData!['supplierId'];
      await FirebaseFirestore.instance
          .collection('suppliers')
          .doc(supplierId)
          .update({'totalProducts': FieldValue.increment(-1)});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Produit supprimé'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context);
      }
    } catch (e) {
      print('❌ Erreur suppression: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
}
