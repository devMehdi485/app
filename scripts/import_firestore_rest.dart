import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

/// 🌱 SCRIPT D'IMPORT DES DONNÉES SEED - VERSION REST API
///
/// Ce script importe les données depuis seed_data.json dans Firebase Firestore
/// en utilisant l'API REST (pas besoin de Firebase SDK).
///
/// CONFIGURATION:
/// 1. Créez un compte Firebase à https://firebase.google.com
/// 2. Obtenez votre PROJECT_ID depuis les paramètres Firebase
/// 3. Activez l'authentification anonyme ou créez une clé API
/// 4. Remplacez les constantes ci-dessous
///
/// UTILISATION:
/// dart run scripts/import_firestore_rest.dart

// ⚙️ CONFIGURATION
const String PROJECT_ID = "comparateur-prix-ouaga";
const String API_KEY = "AIzaSyB21AL9aHOPf_Cs8O1RBiuK21aZhjC8O30";
const String DATABASE_ID = "(default)";

const baseUrl =
    'https://firestore.googleapis.com/v1/projects/$PROJECT_ID/databases/$DATABASE_ID/documents';

void main() async {
  print('🚀 Démarrage du script d\'import (REST API)...\n');

  // Vérification de la configuration
  if (PROJECT_ID == "votre-project-id" || API_KEY == "votre-api-key") {
    print('❌ ERREUR: Configurez PROJECT_ID et API_KEY dans le script!');
    print('   Voir les commentaires en haut du fichier.');
    exit(1);
  }

  try {
    // Charge le fichier JSON
    print('📂 Lecture du fichier seed_data.json...');
    final file = File('data/seed_data.json');

    if (!await file.exists()) {
      throw Exception('❌ Fichier seed_data.json introuvable dans data/');
    }

    final jsonString = await file.readAsString();
    final Map<String, dynamic> data = json.decode(jsonString);
    print('✅ Fichier chargé : ${jsonString.length} caractères\n');

    // Import des données
    await importCategories(data['categories']);
    await importProducts(data['products']);
    await importSuppliers(data['suppliers']);
    await generateSupplierProducts(data['suppliers'], data['products']);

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

/// Importe les catégories
Future<void> importCategories(List<dynamic> categories) async {
  print('📁 Import des catégories...');

  int count = 0;
  for (var category in categories) {
    try {
      final docId = category['id'];
      await createDocument('categories', docId, {
        'name': category['name'],
        'icon': category['icon'],
        'order': category['order'],
      });
      count++;
    } catch (e) {
      print('   ⚠️ Erreur pour ${category['id']}: $e');
    }
  }

  print('✅ $count catégories importées\n');
}

/// Importe les produits
Future<void> importProducts(List<dynamic> products) async {
  print('📦 Import des produits...');

  int count = 0;
  for (var product in products) {
    try {
      final docId = product['id'];
      await createDocument('products', docId, {
        'name': product['name'],
        'category': product['category'],
        'unit': product['unit'],
        'imageUrl': product['imageUrl'],
        'createdAt': {'_type': 'server_timestamp'},
      });

      count++;
      if (count % 10 == 0) {
        stdout.write('\r   Progression : $count/${products.length}');
      }
    } catch (e) {
      print('   ⚠️ Erreur pour ${product['id']}: $e');
    }
  }

  print('\n✅ $count produits importés\n');
}

/// Importe les fournisseurs
Future<void> importSuppliers(List<dynamic> suppliers) async {
  print('🏪 Import des fournisseurs...');

  int count = 0;
  for (var supplier in suppliers) {
    try {
      final supplierId = supplier['id'];
      final userId = 'user_$supplierId';

      // Crée l'utilisateur
      await createDocument('users', userId, {
        'email': '$supplierId@comparateur.bf',
        'role': 'supplier',
        'name': supplier['businessName'],
        'phone': supplier['phone'],
        'createdAt': {'_type': 'server_timestamp'},
        'location': supplier['location'],
      });

      // Crée le profil fournisseur
      await createDocument('suppliers', supplierId, {
        'userId': userId,
        'businessName': supplier['businessName'],
        'description': supplier['description'],
        'location': supplier['location'],
        'phone': supplier['phone'],
        'hasDelivery': supplier['hasDelivery'],
        'verified': supplier['verified'],
        'photoUrl': null,
        'totalProducts': 0,
        'totalViews': _randomInt(50, 500),
        'createdAt': {'_type': 'server_timestamp'},
      });

      count++;
      stdout.write('\r   Progression : $count/${suppliers.length}');
    } catch (e) {
      print('   ⚠️ Erreur pour ${supplier['id']}: $e');
    }
  }

  print('\n✅ $count fournisseurs importés\n');
}

/// Génère les prix par fournisseur
Future<void> generateSupplierProducts(
  List<dynamic> suppliers,
  List<dynamic> products,
) async {
  print('💰 Génération des prix par fournisseur...');
  print('   (chaque fournisseur vend 10-20 produits aléatoires)\n');

  int totalCount = 0;

  for (var supplier in suppliers) {
    final supplierId = supplier['id'];
    final numProducts = _randomInt(10, 20);

    // Sélectionne des produits aléatoires
    final shuffledProducts = List.from(products)..shuffle();
    final selectedProducts = shuffledProducts.take(numProducts);

    int supplierProductCount = 0;

    for (var product in selectedProducts) {
      try {
        final productId = product['id'];
        final docId = '${supplierId}_$productId';

        final price = _generatePrice(product['category'], product['unit']);

        await createDocument('supplier_products', docId, {
          'supplierId': supplierId,
          'productId': productId,
          'price': price,
          'stock': _randomInt(5, 100),
          'isActive': _randomBool(0.9),
          'lastUpdated': {'_type': 'server_timestamp'},
          'priceHistory': [
            {
              'date': {'_type': 'server_timestamp'},
              'price': price,
            }
          ],
        });

        supplierProductCount++;
        totalCount++;
      } catch (e) {
        // Ignore les erreurs individuelles
      }
    }

    // Met à jour le compteur
    try {
      await updateDocument('suppliers', supplierId, {
        'totalProducts': supplierProductCount,
      });
    } catch (e) {
      // Ignore
    }

    stdout.write('\r   Progression : $totalCount prix générés');
  }

  print('\n✅ $totalCount prix générés\n');
}

/// Crée un document Firestore via l'API REST
Future<void> createDocument(
  String collection,
  String docId,
  Map<String, dynamic> data,
) async {
  final url = Uri.parse(
    '$baseUrl/$collection/$docId?key=$API_KEY',
  );

  final body = jsonEncode({'fields': _toFirestoreFields(data)});

  final response = await http.patch(
    url,
    headers: {'Content-Type': 'application/json'},
    body: body,
  );

  if (response.statusCode != 200) {
    throw Exception(
      'Erreur Firestore: ${response.statusCode} - ${response.body}',
    );
  }
}

/// Met à jour un document Firestore
Future<void> updateDocument(
  String collection,
  String docId,
  Map<String, dynamic> data,
) async {
  return createDocument(collection, docId, data);
}

/// Convertit les données en format Firestore
Map<String, dynamic> _toFirestoreFields(Map<String, dynamic> data) {
  final fields = <String, dynamic>{};

  for (var entry in data.entries) {
    fields[entry.key] = _toFirestoreValue(entry.value);
  }

  return fields;
}

/// Convertit une valeur en format Firestore
dynamic _toFirestoreValue(dynamic value) {
  if (value == null) {
    return {'nullValue': null};
  }

  if (value is bool) {
    return {'booleanValue': value};
  }

  if (value is int || value is double) {
    return {'doubleValue': value.toDouble()};
  }

  if (value is String) {
    if (value == '_type:server_timestamp') {
      return {'timestampValue': _getTimestamp()};
    }
    return {'stringValue': value};
  }

  if (value is List) {
    return {
      'arrayValue': {
        'values': value.map(_toFirestoreValue).toList(),
      }
    };
  }

  if (value is Map) {
    if (value['_type'] == 'server_timestamp') {
      return {'timestampValue': _getTimestamp()};
    }
    return {
      'mapValue': {
        'fields': _toFirestoreFields(value.cast<String, dynamic>()),
      }
    };
  }

  // Défaut: traiter comme string
  return {'stringValue': value.toString()};
}

/// Génère un timestamp au format RFC 3339 requis par Firestore
String _getTimestamp() {
  return '${DateTime.now().toUtc().toIso8601String().replaceAll('T', 'T').split('.')[0]}Z';
}

/// Génère un prix réaliste selon la catégorie
double _generatePrice(String category, String unit) {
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

  double multiplier = 1.0;
  if (unit == 'pièce' || unit == 'bouteille' || unit == 'boîte') {
    multiplier = 0.5;
  }

  final min = range['min']! * multiplier;
  final max = range['max']! * multiplier;

  final price =
      min + (max - min) * (DateTime.now().millisecondsSinceEpoch % 100) / 100;
  return (price / 25).round() * 25.0;
}

/// Génère un entier aléatoire
int _randomInt(int min, int max) {
  return min + (DateTime.now().microsecondsSinceEpoch % (max - min + 1));
}

/// Génère un booléen aléatoire
bool _randomBool(double probability) {
  return (DateTime.now().microsecondsSinceEpoch % 100) / 100 < probability;
}
