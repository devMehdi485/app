import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

/// 🌱 SCRIPT D'IMPORT DES DONNÉES SEED
///
/// Ce script importe les données depuis seed_data.json dans Firebase Firestore.
///
/// UTILISATION :
/// 1. Assurez-vous que Firebase est configuré dans votre projet
/// 2. Placez seed_data.json dans le dossier data/
/// 3. Exécutez : dart run scripts/import_firestore.dart
///
/// ATTENTION : Ce script va créer des données dans votre base Firestore !

void main() async {
  print('🚀 Démarrage du script d\'import...\n');

  try {
    // Initialise Firebase
    print('📱 Initialisation de Firebase...');
    await Firebase.initializeApp();
    print('✅ Firebase initialisé\n');

    // Charge le fichier JSON
    print('📂 Lecture du fichier seed_data.json...');
    final file = File('data/seed_data.json');

    if (!await file.exists()) {
      throw Exception('❌ Fichier seed_data.json introuvable dans data/');
    }

    final jsonString = await file.readAsString();
    final Map<String, dynamic> data = json.decode(jsonString);
    print('✅ Fichier chargé : ${jsonString.length} caractères\n');

    // Récupère l'instance Firestore
    final firestore = FirebaseFirestore.instance;

    // Import des catégories
    await importCategories(firestore, data['categories']);

    // Import des produits
    await importProducts(firestore, data['products']);

    // Import des fournisseurs
    await importSuppliers(firestore, data['suppliers']);

    // Génération des prix par fournisseur
    await generateSupplierProducts(
        firestore, data['suppliers'], data['products']);

    print('\n🎉 Import terminé avec succès !');
    print('📊 Résumé :');
    print('   - ${data['categories'].length} catégories');
    print('   - ${data['products'].length} produits');
    print('   - ${data['suppliers'].length} fournisseurs');
    print('   - ~${data['suppliers'].length * 15} prix générés (moyenne)\n');
  } catch (e) {
    print('\n❌ Erreur lors de l\'import : $e');
    exit(1);
  }
}

/// Import des catégories
Future<void> importCategories(
  FirebaseFirestore firestore,
  List<dynamic> categories,
) async {
  print('📁 Import des catégories...');

  final batch = firestore.batch();
  int count = 0;

  for (var category in categories) {
    final docRef = firestore.collection('categories').doc(category['id']);

    batch.set(docRef, {
      'name': category['name'],
      'icon': category['icon'],
      'order': category['order'],
    });

    count++;
  }

  await batch.commit();
  print('✅ $count catégories importées\n');
}

/// Import des produits globaux
Future<void> importProducts(
  FirebaseFirestore firestore,
  List<dynamic> products,
) async {
  print('📦 Import des produits...');

  int count = 0;

  // On utilise plusieurs batch car limite de 500 opérations/batch
  for (var i = 0; i < products.length; i += 400) {
    final batch = firestore.batch();
    final chunk = products.skip(i).take(400);

    for (var product in chunk) {
      final docRef = firestore.collection('products').doc(product['id']);

      batch.set(docRef, {
        'name': product['name'],
        'category': product['category'],
        'unit': product['unit'],
        'imageUrl': product['imageUrl'],
        'createdAt': FieldValue.serverTimestamp(),
      });

      count++;

      // Affiche la progression
      if (count % 10 == 0) {
        stdout.write('\r   Progression : $count/${products.length}');
      }
    }

    await batch.commit();
  }

  print('\n✅ $count produits importés\n');
}

/// Import des fournisseurs
Future<void> importSuppliers(
  FirebaseFirestore firestore,
  List<dynamic> suppliers,
) async {
  print('🏪 Import des fournisseurs...');

  int count = 0;

  for (var supplier in suppliers) {
    // Crée d'abord un utilisateur fictif (normalement créé via Firebase Auth)
    final userId = 'user_${supplier['id']}';

    await firestore.collection('users').doc(userId).set({
      'email': '${supplier['id']}@comparateur.bf',
      'role': 'supplier',
      'name': supplier['businessName'],
      'phone': supplier['phone'],
      'createdAt': FieldValue.serverTimestamp(),
      'location': supplier['location'],
    });

    // Crée le profil fournisseur
    await firestore.collection('suppliers').doc(supplier['id']).set({
      'userId': userId,
      'businessName': supplier['businessName'],
      'description': supplier['description'],
      'location': supplier['location'],
      'phone': supplier['phone'],
      'hasDelivery': supplier['hasDelivery'],
      'verified': supplier['verified'],
      'photoUrl': null,
      'totalProducts': 0, // Sera mis à jour après
      'totalViews': _randomInt(50, 500),
      'createdAt': FieldValue.serverTimestamp(),
    });

    count++;
    stdout.write('\r   Progression : $count/${suppliers.length}');
  }

  print('\n✅ $count fournisseurs importés\n');
}

/// Génère les prix par fournisseur (supplier_products)
Future<void> generateSupplierProducts(
  FirebaseFirestore firestore,
  List<dynamic> suppliers,
  List<dynamic> products,
) async {
  print('💰 Génération des prix par fournisseur...');
  print('   (chaque fournisseur vend 10-20 produits aléatoires)\n');

  int totalCount = 0;

  for (var supplier in suppliers) {
    final supplierId = supplier['id'];

    // Chaque fournisseur vend entre 10 et 20 produits
    final numProducts = _randomInt(10, 20);

    // Sélectionne des produits aléatoires
    final shuffledProducts = List.from(products)..shuffle();
    final selectedProducts = shuffledProducts.take(numProducts);

    int supplierProductCount = 0;

    for (var product in selectedProducts) {
      final productId = product['id'];
      final docId = '${supplierId}_$productId';

      // Génère un prix aléatoire réaliste selon la catégorie
      final price = _generatePrice(product['category'], product['unit']);

      await firestore.collection('supplier_products').doc(docId).set({
        'supplierId': supplierId,
        'productId': productId,
        'price': price,
        'stock': _randomInt(5, 100),
        'isActive': _randomBool(0.9), // 90% de chance d'être actif
        'lastUpdated': FieldValue.serverTimestamp(),
        'priceHistory': [
          {
            'date': FieldValue.serverTimestamp(),
            'price': price,
          }
        ],
      });

      supplierProductCount++;
      totalCount++;
    }

    // Met à jour le compteur de produits du fournisseur
    await firestore.collection('suppliers').doc(supplierId).update({
      'totalProducts': supplierProductCount,
    });

    stdout.write('\r   Progression : $totalCount prix générés');
  }

  print('\n✅ $totalCount prix générés\n');
}

/// Génère un prix réaliste selon la catégorie (en FCFA)
double _generatePrice(String category, String unit) {
  // Prix de base selon la catégorie
  final Map<String, Map<String, double>> priceRanges = {
    'Légumes': {'min': 200, 'max': 800},
    'Fruits': {'min': 300, 'max': 1500},
    'Céréales': {'min': 400, 'max': 1200},
    'Viandes & Poissons': {'min': 2000, 'max': 5000},
    'Boissons': {'min': 150, 'max': 1000},
    'Produits laitiers': {'min': 500, 'max': 2500},
    'Épices & Condiments': {'min': 100, 'max': 1500},
    'Autres': {'min': 250, 'max': 2000},
  };

  final range = priceRanges[category] ?? {'min': 200, 'max': 1000};

  // Ajustement selon l'unité
  double multiplier = 1.0;
  if (unit == 'pièce' || unit == 'bouteille' || unit == 'boîte') {
    multiplier = 0.5; // Prix à l'unité généralement plus bas
  }

  final min = range['min']! * multiplier;
  final max = range['max']! * multiplier;

  // Prix aléatoire arrondi à 25 FCFA près
  final price =
      min + (max - min) * (DateTime.now().millisecondsSinceEpoch % 100) / 100;
  return (price / 25).round() * 25.0;
}

/// Génère un entier aléatoire entre min et max
int _randomInt(int min, int max) {
  return min + (DateTime.now().microsecondsSinceEpoch % (max - min + 1));
}

/// Génère un booléen aléatoire avec une probabilité donnée
bool _randomBool(double probability) {
  return (DateTime.now().microsecondsSinceEpoch % 100) / 100 < probability;
}
