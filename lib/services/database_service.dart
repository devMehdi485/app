import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../models/supplier_model.dart';
import '../models/supplier_product_model.dart';
import '../utils/seed_data.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==================== PRODUITS ====================

  // Récupérer TOUS les produits
  Future<List<ProductModel>> getAllProducts() async {
    try {
      print('📥 Récupération de tous les produits...');

      QuerySnapshot snapshot =
          await _firestore.collection('products').orderBy('name').get();

      List<ProductModel> products =
          snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList();

      print('✅ ${products.length} produits récupérés');
      return products;
    } catch (e) {
      print('❌ Erreur récupération produits: $e');
      return [];
    }
  }

  // Rechercher des produits par nom
  Future<List<ProductModel>> searchProducts(String query) async {
    try {
      print('🔍 Recherche produits: $query');

      // Note: Firestore ne supporte pas LIKE, donc on récupère tout et on filtre
      QuerySnapshot snapshot = await _firestore.collection('products').get();

      List<ProductModel> products = snapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .where(
            (product) =>
                product.name.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();

      print('✅ ${products.length} résultats trouvés');
      return products;
    } catch (e) {
      print('❌ Erreur recherche: $e');
      return [];
    }
  }

  // Récupérer produits par catégorie
  Future<List<ProductModel>> getProductsByCategory(String category) async {
    try {
      print('📥 Produits catégorie: $category');

      QuerySnapshot snapshot = await _firestore
          .collection('products')
          .where('category', isEqualTo: category)
          .get();

      List<ProductModel> products =
          snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList();

      print('✅ ${products.length} produits dans $category');
      return products;
    } catch (e) {
      print('❌ Erreur: $e');
      return [];
    }
  }

  // ==================== PRIX PAR FOURNISSEUR ====================

  // Récupérer les prix d'un produit chez tous les fournisseurs
  Future<List<SupplierProductModel>> getProductPrices(String productId) async {
    try {
      print('💰 Récupération prix pour produit: $productId');

      // Note: On récupère tous les supplier_products pour ce produit
      // Le filtre isActive peut être appliqué côté UI si nécessaire
      QuerySnapshot snapshot = await _firestore
          .collection('supplier_products')
          .where('productId', isEqualTo: productId)
          .get();

      List<SupplierProductModel> prices = snapshot.docs
          .map((doc) => SupplierProductModel.fromFirestore(doc))
          .toList();

      print('✅ ${prices.length} prix trouvés');
      return prices;
    } catch (e) {
      print('❌ Erreur récupération prix: $e');
      return [];
    }
  }

  // ==================== FOURNISSEURS ====================

  // Récupérer TOUS les fournisseurs
  Future<List<SupplierModel>> getAllSuppliers() async {
    try {
      print('📥 Récupération fournisseurs...');

      // Note: On récupère tous les fournisseurs sans filtrer par verified
      // pour que les consommateurs voient aussi les nouveaux fournisseurs
      QuerySnapshot snapshot = await _firestore
          .collection('suppliers')
          .get();

      List<SupplierModel> suppliers =
          snapshot.docs.map((doc) => SupplierModel.fromFirestore(doc)).toList();

      print('✅ ${suppliers.length} fournisseurs récupérés');
      return suppliers;
    } catch (e) {
      print('❌ Erreur: $e');
      return [];
    }
  }

  // Récupérer UN fournisseur par ID
  Future<SupplierModel?> getSupplier(String supplierId) async {
    try {
      print('📥 Récupération fournisseur: $supplierId');

      DocumentSnapshot doc =
          await _firestore.collection('suppliers').doc(supplierId).get();

      if (!doc.exists) {
        print('❌ Fournisseur non trouvé');
        return null;
      }

      return SupplierModel.fromFirestore(doc);
    } catch (e) {
      print('❌ Erreur: $e');
      return null;
    }
  }

  // Récupérer le fournisseur par userId
  Future<SupplierModel?> getSupplierByUserId(String userId) async {
    try {
      print('📥 Recherche fournisseur pour userId: $userId');

      QuerySnapshot snapshot = await _firestore
          .collection('suppliers')
          .where('userId', isEqualTo: userId)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        print('❌ Aucun fournisseur trouvé');
        return null;
      }

      return SupplierModel.fromFirestore(snapshot.docs.first);
    } catch (e) {
      print('❌ Erreur: $e');
      return null;
    }
  }

  // Créer un profil fournisseur
  Future<String?> createSupplier(SupplierModel supplier) async {
    try {
      print('📝 Création fournisseur: ${supplier.businessName}');

      await _firestore
          .collection('suppliers')
          .doc(supplier.id)
          .set(supplier.toFirestore());

      print('✅ Fournisseur créé');
      return null; // succès
    } catch (e) {
      print('❌ Erreur création: $e');
      return 'Erreur lors de la création';
    }
  }

  // ==================== GESTION CATALOGUE FOURNISSEUR ====================

  // Récupérer les produits d'un fournisseur
  Future<List<SupplierProductModel>> getSupplierProducts(
    String supplierId,
  ) async {
    try {
      print('📥 Produits du fournisseur: $supplierId');

      QuerySnapshot snapshot = await _firestore
          .collection('supplier_products')
          .where('supplierId', isEqualTo: supplierId)
          .get();

      List<SupplierProductModel> products = snapshot.docs
          .map((doc) => SupplierProductModel.fromFirestore(doc))
          .toList();

      print('✅ ${products.length} produits trouvés');
      return products;
    } catch (e) {
      print('❌ Erreur: $e');
      return [];
    }
  }

  // Ajouter un produit au catalogue fournisseur
  Future<String?> addSupplierProduct(SupplierProductModel product) async {
    try {
      print('➕ Ajout produit fournisseur');

      await _firestore
          .collection('supplier_products')
          .doc(product.id)
          .set(product.toFirestore());

      // Incrémenter le compteur de produits du fournisseur
      await _firestore.collection('suppliers').doc(product.supplierId).update({
        'totalProducts': FieldValue.increment(1),
      });

      print('✅ Produit ajouté');
      return null;
    } catch (e) {
      print('❌ Erreur ajout: $e');
      return 'Erreur lors de l\'ajout';
    }
  }

  // Mettre à jour un produit fournisseur
  Future<String?> updateSupplierProduct(SupplierProductModel product) async {
    try {
      print('📝 Mise à jour produit: ${product.id}');

      await _firestore
          .collection('supplier_products')
          .doc(product.id)
          .update(product.toFirestore());

      print('✅ Produit mis à jour');
      return null;
    } catch (e) {
      print('❌ Erreur mise à jour: $e');
      return 'Erreur lors de la mise à jour';
    }
  }

  // Supprimer un produit fournisseur
  Future<String?> deleteSupplierProduct(
    String productId,
    String supplierId,
  ) async {
    try {
      print('🗑️ Suppression produit: $productId');

      await _firestore.collection('supplier_products').doc(productId).delete();

      // Décrémenter le compteur
      await _firestore.collection('suppliers').doc(supplierId).update({
        'totalProducts': FieldValue.increment(-1),
      });

      print('✅ Produit supprimé');
      return null;
    } catch (e) {
      print('❌ Erreur suppression: $e');
      return 'Erreur lors de la suppression';
    }
  }

  // ==================== STATISTIQUES ====================

  // Incrémenter les vues d'un fournisseur
  Future<void> incrementSupplierViews(String supplierId) async {
    try {
      await _firestore.collection('suppliers').doc(supplierId).update({
        'totalViews': FieldValue.increment(1),
      });

      print('✅ Vue comptabilisée');
    } catch (e) {
      print('❌ Erreur: $e');
    }
  }

  // ==================== INITIALISATION ====================

  /// Initialiser la base de données avec le seed data.
  /// Si [force] vaut false, on saute le reseed si des fournisseurs existent déjà.
  Future<void> initializeSeedData({bool force = false}) async {
    try {
      if (!force) {
        // Vérifier si la DB contient déjà des fournisseurs
        final existing =
            await _firestore.collection('suppliers').limit(1).get();
        if (existing.docs.isNotEmpty) {
          print(
              "ℹ️ Seed data détecté, saut du reseed (utilisez force:true pour forcer le reseed).");
          return;
        }
      }

      print('🔄 Réinitialisation de la base de données...');

      // Clear + reseed
      await SeedData.clearSeedData();
      await SeedData.seedSuppliers();

      print('✅ Base de données réinitialisée avec succès');
    } catch (e) {
      print('❌ Erreur initialisation: $e');
    }
  }
}
