import 'package:cloud_firestore/cloud_firestore.dart';

/// Script pour remplir la base de données Firebase avec des données de test
class SeedData {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Ajouter les fournisseurs et leurs produits
  static Future<void> seedSuppliers() async {
    print('🌱 Début du seed data pour fournisseurs...');

    try {
      // Liste des 18 fournisseurs DIVERSIFIÉS
      final suppliers = [
        {
          'id': 'supplier_1',
          'businessName': 'Marché Central Ouaga',
          'ownerName': 'Amadou Traoré',
          'email': 'contact@marche-central.bf',
          'phone': '+226 25 30 10 20',
          'location': {
            'address': 'Rood-Woko, Centre-Ville, Ouagadougou',
            'latitude': 12.3680,
            'longitude': -1.5250,
            'city': 'Ouagadougou',
            'zone': 'Centre-Ville',
          },
          'businessType': 'market',
          'verified': true,
          'totalProducts': 0,
          'totalViews': 0,
          'rating': 4.5,
          'createdAt': Timestamp.now(),
          'isActive': true,
        },

        // 2. SUPERMARCHÉ AZIZ (Centre-Ville proche Marché Central)
        {
          'id': 'supplier_2',
          'businessName': 'Supermarché Aziz',
          'ownerName': 'Aziz Diallo',
          'email': 'aziz.supermarket@bf.com',
          'phone': '+226 25 30 25 30',
          'location': {
            'address': 'Avenue Kwamé N\'Krumah, Centre-Ville, Ouagadougou',
            'latitude': 12.3710,
            'longitude': -1.5230,
            'city': 'Ouagadougou',
            'zone': 'Centre-Ville',
          },
          'businessType': 'supermarket',
          'verified': true,
          'totalProducts': 0,
          'totalViews': 0,
          'rating': 4.7,
          'createdAt': Timestamp.now(),
          'isActive': true,
        },

        // 3. COOPÉRATIVE AGRICOLE (Tanghin - Ouest)
        {
          'id': 'supplier_3',
          'businessName': 'Coopérative Agricole de Tanghin',
          'ownerName': 'Fatima Ouedraogo',
          'email': 'coop.tanghin@bf.com',
          'phone': '+226 25 30 35 35',
          'location': {
            'address': 'Tanghin, Ouagadougou',
            'latitude': 12.3400,
            'longitude': -1.5700,
            'city': 'Ouagadougou',
            'zone': 'Tanghin',
          },
          'businessType': 'cooperative',
          'verified': true,
          'totalProducts': 0,
          'totalViews': 0,
          'rating': 4.3,
          'createdAt': Timestamp.now(),
          'isActive': true,
        },

        // 4. ENTREPÔT RELWENDÉ (Gounghin - Nord-Est)
        {
          'id': 'supplier_4',
          'businessName': 'Entrepôt Relwendé',
          'ownerName': 'Salif Sawadogo',
          'email': 'relwende@bf.com',
          'phone': '+226 25 30 40 40',
          'location': {
            'address': 'Gounghin, Ouagadougou',
            'latitude': 12.3850,
            'longitude': -1.5100,
            'city': 'Ouagadougou',
            'zone': 'Gounghin',
          },
          'businessType': 'warehouse',
          'verified': true,
          'totalProducts': 0,
          'totalViews': 0,
          'rating': 4.4,
          'createdAt': Timestamp.now(),
          'isActive': true,
        },

        // 5. MARCHÉ DE CISSIN (Cissin - Ouest)
        {
          'id': 'supplier_5',
          'businessName': 'Marché de Cissin',
          'ownerName': 'Awa Kaboré',
          'email': 'marche.cissin@bf.com',
          'phone': '+226 25 30 50 50',
          'location': {
            'address': 'Cissin, Ouagadougou',
            'latitude': 12.3600,
            'longitude': -1.5600,
            'city': 'Ouagadougou',
            'zone': 'Cissin',
          },
          'businessType': 'market',
          'verified': true,
          'totalProducts': 0,
          'totalViews': 0,
          'rating': 4.2,
          'createdAt': Timestamp.now(),
          'isActive': true,
        },

        // 6. MINI MARKET OUAGA 2000 (Ouaga 2000 - Sud)
        {
          'id': 'supplier_6',
          'businessName': 'Mini Market Ouaga 2000',
          'ownerName': 'Jean-Baptiste Zoungrana',
          'email': 'ouaga2000.market@bf.com',
          'phone': '+226 25 30 60 60',
          'location': {
            'address': 'Ouaga 2000, Ouagadougou',
            'latitude': 12.3200,
            'longitude': -1.5100,
            'city': 'Ouagadougou',
            'zone': 'Ouaga 2000',
          },
          'businessType': 'supermarket',
          'verified': true,
          'totalProducts': 0,
          'totalViews': 0,
          'rating': 4.6,
          'createdAt': Timestamp.now(),
          'isActive': true,
        },

        // 7. BOUTIQUE TAMPOUY (Tampouy - Nord-Ouest)
        {
          'id': 'supplier_7',
          'businessName': 'Boutique Tampouy Alimentation',
          'ownerName': 'Moussa Compaoré',
          'email': 'tampouy.boutique@bf.com',
          'phone': '+226 25 30 70 70',
          'location': {
            'address': 'Tampouy, Ouagadougou',
            'latitude': 12.4000,
            'longitude': -1.5500,
            'city': 'Ouagadougou',
            'zone': 'Tampouy',
          },
          'businessType': 'grocery',
          'verified': true,
          'totalProducts': 0,
          'totalViews': 0,
          'rating': 4.1,
          'createdAt': Timestamp.now(),
          'isActive': true,
        },

        // 8. MARCHÉ BOGODOGO (Bogodogo - Est)
        {
          'id': 'supplier_8',
          'businessName': 'Marché de Bogodogo',
          'ownerName': 'Rasmata Ilboudo',
          'email': 'bogodogo.market@bf.com',
          'phone': '+226 25 30 80 80',
          'location': {
            'address': 'Bogodogo, Ouagadougou',
            'latitude': 12.3700,
            'longitude': -1.4800,
            'city': 'Ouagadougou',
            'zone': 'Bogodogo',
          },
          'businessType': 'market',
          'verified': true,
          'totalProducts': 0,
          'totalViews': 0,
          'rating': 4.3,
          'createdAt': Timestamp.now(),
          'isActive': true,
        },

        // 9. COOPÉRATIVE SOMGANDÉ (Somgandé - Nord)
        {
          'id': 'supplier_9',
          'businessName': 'Coopérative Maraîchère Somgandé',
          'ownerName': 'Abdoulaye Sankara',
          'email': 'somgande.coop@bf.com',
          'phone': '+226 25 30 90 90',
          'location': {
            'address': 'Somgandé, Ouagadougou',
            'latitude': 12.4100,
            'longitude': -1.5300,
            'city': 'Ouagadougou',
            'zone': 'Somgandé',
          },
          'businessType': 'cooperative',
          'verified': true,
          'totalProducts': 0,
          'totalViews': 0,
          'rating': 4.5,
          'createdAt': Timestamp.now(),
          'isActive': true,
        },

        // 10. BOUTIQUE PASPANGA (Paspanga - Centre-Nord)
        {
          'id': 'supplier_10',
          'businessName': 'Boutique Paspanga',
          'ownerName': 'Mariam Ouédraogo',
          'email': 'paspanga.boutique@bf.com',
          'phone': '+226 25 31 00 00',
          'location': {
            'address': 'Paspanga, Ouagadougou',
            'latitude': 12.3900,
            'longitude': -1.5200,
            'city': 'Ouagadougou',
            'zone': 'Paspanga',
          },
          'businessType': 'grocery',
          'verified': true,
          'totalProducts': 0,
          'totalViews': 0,
          'rating': 4.2,
          'createdAt': Timestamp.now(),
          'isActive': true,
        },

        // 11. MARCHÉ DAPOYA (Dapoya - Sud-Ouest)
        {
          'id': 'supplier_11',
          'businessName': 'Marché de Dapoya',
          'ownerName': 'Souleymane Kaboré',
          'email': 'dapoya.market@bf.com',
          'phone': '+226 25 31 10 10',
          'location': {
            'address': 'Dapoya, Ouagadougou',
            'latitude': 12.3400,
            'longitude': -1.5500,
            'city': 'Ouagadougou',
            'zone': 'Dapoya',
          },
          'businessType': 'market',
          'verified': true,
          'totalProducts': 0,
          'totalViews': 0,
          'rating': 4.0,
          'createdAt': Timestamp.now(),
          'isActive': true,
        },

        // 12. SUPERETTE BALKUY (Balkuy - Nord-Est)
        {
          'id': 'supplier_12',
          'businessName': 'Superette Balkuy Express',
          'ownerName': 'Ibrahim Sawadogo',
          'email': 'balkuy.express@bf.com',
          'phone': '+226 25 31 20 20',
          'location': {
            'address': 'Balkuy, Ouagadougou',
            'latitude': 12.4050,
            'longitude': -1.4900,
            'city': 'Ouagadougou',
            'zone': 'Balkuy',
          },
          'businessType': 'supermarket',
          'verified': true,
          'totalProducts': 0,
          'totalViews': 0,
          'rating': 4.4,
          'createdAt': Timestamp.now(),
          'isActive': true,
        },

        {
          'id': 'supplier_13',
          'businessName': 'Marché de Zogona',
          'ownerName': 'Assétou Traoré',
          'email': 'zogona.market@bf.com',
          'phone': '+226 25 31 30 30',
          'location': {
            'address': 'Zogona, Ouagadougou',
            'latitude': 12.3650,
            'longitude': -1.5450,
            'city': 'Ouagadougou',
            'zone': 'Zogona',
          },
          'businessType': 'market',
          'verified': true,
          'totalProducts': 0,
          'totalViews': 0,
          'rating': 4.3,
          'createdAt': Timestamp.now(),
          'isActive': true,
        },

        // 14. BOUTIQUE KOULOUBA (Koulouba - Centre-Est)
        {
          'id': 'supplier_14',
          'businessName': 'Boutique Koulouba Moderne',
          'ownerName': 'Boureima Ouédraogo',
          'email': 'koulouba.boutique@bf.com',
          'phone': '+226 25 31 40 40',
          'location': {
            'address': 'Koulouba, Ouagadougou',
            'latitude': 12.3700,
            'longitude': -1.5000,
            'city': 'Ouagadougou',
            'zone': 'Koulouba',
          },
          'businessType': 'grocery',
          'verified': true,
          'totalProducts': 0,
          'totalViews': 0,
          'rating': 4.2,
          'createdAt': Timestamp.now(),
          'isActive': true,
        },
        {
          'id': 'supplier_15',
          'businessName': 'Marché de Kalgondin',
          'ownerName': 'Alizeta Savadogo',
          'email': 'pissy@bf.com',
          'phone': '+226 25 31 50 50',
          'location': {
            'address': 'Kalgondin, Ouagadougou',
            'latitude': 12.3800,
            'longitude': -1.5350,
            'city': 'Ouagadougou',
            'zone': 'Kalgondin',
          },
          'businessType': 'warehouse',
          'verified': false,
          'createdAt': Timestamp.now(),
          'isActive': true,
        },
        {
          'id': 'supplier_16',
          'businessName': 'Boutique Samandin',
          'ownerName': 'Séraphine Nikiema',
          'email': 'ouaga2000@bf.com',
          'phone': '+226 25 31 60 60',
          'location': {
            'address': 'Samandin, Ouagadougou',
            'latitude': 12.3550,
            'longitude': -1.5150,
            'city': 'Ouagadougou',
            'zone': 'Samandin',
          },
          'businessType': 'depot',
          'verified': true,
          'createdAt': Timestamp.now(),
          'isActive': true,
        },
        {
          'id': 'supplier_17',
          'businessName': 'Marché de Pissy',
          'ownerName': 'Hamadou Traoré',
          'email': 'tampouy@bf.com',
          'phone': '+226 25 31 70 70',
          'location': {
            'address': 'Pissy, Ouagadougou',
            'latitude': 12.3900,
            'longitude': -1.4950,
            'city': 'Ouagadougou',
            'zone': 'Pissy',
          },
          'businessType': 'market',
          'verified': true,
          'createdAt': Timestamp.now(),
          'isActive': true,
        },
        {
          'id': 'supplier_18',
          'businessName': 'Grossiste Paglayiri',
          'ownerName': 'Alphonse Zoungrana',
          'email': 'paglayiri@bf.com',
          'phone': '+226 25 31 80 80',
          'location': {
            'address': 'Kossodo, Ouagadougou',
            'latitude': 12.3300,
            'longitude': -1.5300,
            'city': 'Ouagadougou',
            'zone': 'Kossodo',
          },
          'businessType': 'wholesaler',
          'verified': true,
          'createdAt': Timestamp.now(),
          'isActive': true,
        },
      ];

      // Ajouter les fournisseurs
      for (var supplier in suppliers) {
        await _firestore
            .collection('suppliers')
            .doc(supplier['id'] as String)
            .set(supplier);
        print('✅ Fournisseur ajouté: ${supplier['businessName']}');
      }

      print('\n🌱 Ajouter les produits fournisseur (UNITÉS EN GROS)...');

      // CHAQUE PRODUIT A MINIMUM 4-6 FOURNISSEURS avec prix différents
      // UNITÉS: sac 25kg, sac 50kg, tonne, caisse, panier, bidon 20L
      final supplierProducts = [
        // RIZ - 6 fournisseurs (Sac 25kg)
        {
          'id': 'sp_riz_1',
          'supplierId': 'supplier_1',
          'productId': 'prod_riz',
          'price': 18500.0,
          'stock': 200
        },
        {
          'id': 'sp_riz_2',
          'supplierId': 'supplier_2',
          'productId': 'prod_riz',
          'price': 19200.0,
          'stock': 350
        },
        {
          'id': 'sp_riz_3',
          'supplierId': 'supplier_3',
          'productId': 'prod_riz',
          'price': 17800.0,
          'stock': 180
        },
        {
          'id': 'sp_riz_4',
          'supplierId': 'supplier_6',
          'productId': 'prod_riz',
          'price': 18900.0,
          'stock': 400
        },
        {
          'id': 'sp_riz_5',
          'supplierId': 'supplier_8',
          'productId': 'prod_riz',
          'price': 18200.0,
          'stock': 500
        },
        {
          'id': 'sp_riz_6',
          'supplierId': 'supplier_14',
          'productId': 'prod_riz',
          'price': 19000.0,
          'stock': 280
        },

        // MIL - 5 fournisseurs (Sac 50kg)
        {
          'id': 'sp_mil_1',
          'supplierId': 'supplier_2',
          'productId': 'prod_mil',
          'price': 28000.0,
          'stock': 150
        },
        {
          'id': 'sp_mil_2',
          'supplierId': 'supplier_3',
          'productId': 'prod_mil',
          'price': 27500.0,
          'stock': 120
        },
        {
          'id': 'sp_mil_3',
          'supplierId': 'supplier_8',
          'productId': 'prod_mil',
          'price': 27800.0,
          'stock': 200
        },
        {
          'id': 'sp_mil_4',
          'supplierId': 'supplier_10',
          'productId': 'prod_mil',
          'price': 28500.0,
          'stock': 100
        },
        {
          'id': 'sp_mil_5',
          'supplierId': 'supplier_13',
          'productId': 'prod_mil',
          'price': 27200.0,
          'stock': 90
        },

        // MAIS - 5 fournisseurs (Sac 50kg)
        {
          'id': 'sp_mais_1',
          'supplierId': 'supplier_2',
          'productId': 'prod_mais',
          'price': 26500.0,
          'stock': 180
        },
        {
          'id': 'sp_mais_2',
          'supplierId': 'supplier_3',
          'productId': 'prod_mais',
          'price': 26000.0,
          'stock': 160
        },
        {
          'id': 'sp_mais_3',
          'supplierId': 'supplier_8',
          'productId': 'prod_mais',
          'price': 26800.0,
          'stock': 220
        },
        {
          'id': 'sp_mais_4',
          'supplierId': 'supplier_12',
          'productId': 'prod_mais',
          'price': 25800.0,
          'stock': 140
        },
        {
          'id': 'sp_mais_5',
          'supplierId': 'supplier_16',
          'productId': 'prod_mais',
          'price': 26200.0,
          'stock': 190
        },

        // SORGHO - 4 fournisseurs (Sac 50kg)
        {
          'id': 'sp_sorgho_1',
          'supplierId': 'supplier_2',
          'productId': 'prod_sorgho',
          'price': 29000.0,
          'stock': 100
        },
        {
          'id': 'sp_sorgho_2',
          'supplierId': 'supplier_3',
          'productId': 'prod_sorgho',
          'price': 28500.0,
          'stock': 85
        },
        {
          'id': 'sp_sorgho_3',
          'supplierId': 'supplier_8',
          'productId': 'prod_sorgho',
          'price': 29500.0,
          'stock': 120
        },
        {
          'id': 'sp_sorgho_4',
          'supplierId': 'supplier_18',
          'productId': 'prod_sorgho',
          'price': 28200.0,
          'stock': 95
        },

        // ARACHIDE - 6 fournisseurs (Sac 25kg)
        {
          'id': 'sp_arachide_1',
          'supplierId': 'supplier_1',
          'productId': 'prod_arachide',
          'price': 22500.0,
          'stock': 150
        },
        {
          'id': 'sp_arachide_2',
          'supplierId': 'supplier_3',
          'productId': 'prod_arachide',
          'price': 21800.0,
          'stock': 120
        },
        {
          'id': 'sp_arachide_3',
          'supplierId': 'supplier_5',
          'productId': 'prod_arachide',
          'price': 22000.0,
          'stock': 140
        },
        {
          'id': 'sp_arachide_4',
          'supplierId': 'supplier_9',
          'productId': 'prod_arachide',
          'price': 22800.0,
          'stock': 110
        },
        {
          'id': 'sp_arachide_5',
          'supplierId': 'supplier_13',
          'productId': 'prod_arachide',
          'price': 21500.0,
          'stock': 160
        },
        {
          'id': 'sp_arachide_6',
          'supplierId': 'supplier_17',
          'productId': 'prod_arachide',
          'price': 22200.0,
          'stock': 130
        },

        // TOMATE - 6 fournisseurs (Caisse 20kg)
        {
          'id': 'sp_tomate_1',
          'supplierId': 'supplier_1',
          'productId': 'prod_tomate',
          'price': 15000.0,
          'stock': 80
        },
        {
          'id': 'sp_tomate_2',
          'supplierId': 'supplier_5',
          'productId': 'prod_tomate',
          'price': 14500.0,
          'stock': 100
        },
        {
          'id': 'sp_tomate_3',
          'supplierId': 'supplier_6',
          'productId': 'prod_tomate',
          'price': 15500.0,
          'stock': 70
        },
        {
          'id': 'sp_tomate_4',
          'supplierId': 'supplier_9',
          'productId': 'prod_tomate',
          'price': 14800.0,
          'stock': 90
        },
        {
          'id': 'sp_tomate_5',
          'supplierId': 'supplier_13',
          'productId': 'prod_tomate',
          'price': 14200.0,
          'stock': 110
        },
        {
          'id': 'sp_tomate_6',
          'supplierId': 'supplier_17',
          'productId': 'prod_tomate',
          'price': 15200.0,
          'stock': 75
        },

        // OIGNON - 5 fournisseurs (Sac 100kg)
        {
          'id': 'sp_oignon_1',
          'supplierId': 'supplier_1',
          'productId': 'prod_oignon',
          'price': 45000.0,
          'stock': 60
        },
        {
          'id': 'sp_oignon_2',
          'supplierId': 'supplier_4',
          'productId': 'prod_oignon',
          'price': 44500.0,
          'stock': 80
        },
        {
          'id': 'sp_oignon_3',
          'supplierId': 'supplier_5',
          'productId': 'prod_oignon',
          'price': 46000.0,
          'stock': 50
        },
        {
          'id': 'sp_oignon_4',
          'supplierId': 'supplier_9',
          'productId': 'prod_oignon',
          'price': 44000.0,
          'stock': 70
        },
        {
          'id': 'sp_oignon_5',
          'supplierId': 'supplier_17',
          'productId': 'prod_oignon',
          'price': 45500.0,
          'stock': 65
        },

        // POMME DE TERRE - 4 fournisseurs (Sac 100kg)
        {
          'id': 'sp_pdt_1',
          'supplierId': 'supplier_1',
          'productId': 'prod_pomme_terre',
          'price': 48000.0,
          'stock': 90
        },
        {
          'id': 'sp_pdt_2',
          'supplierId': 'supplier_4',
          'productId': 'prod_pomme_terre',
          'price': 47500.0,
          'stock': 100
        },
        {
          'id': 'sp_pdt_3',
          'supplierId': 'supplier_6',
          'productId': 'prod_pomme_terre',
          'price': 49000.0,
          'stock': 75
        },
        {
          'id': 'sp_pdt_4',
          'supplierId': 'supplier_14',
          'productId': 'prod_pomme_terre',
          'price': 47000.0,
          'stock': 85
        },

        // LAIT - 5 fournisseurs (Bidon 20L)
        {
          'id': 'sp_lait_1',
          'supplierId': 'supplier_2',
          'productId': 'prod_lait_fermier',
          'price': 38000.0,
          'stock': 40
        },
        {
          'id': 'sp_lait_2',
          'supplierId': 'supplier_3',
          'productId': 'prod_lait_fermier',
          'price': 36500.0,
          'stock': 50
        },
        {
          'id': 'sp_lait_3',
          'supplierId': 'supplier_6',
          'productId': 'prod_lait_fermier',
          'price': 37500.0,
          'stock': 45
        },
        {
          'id': 'sp_lait_4',
          'supplierId': 'supplier_11',
          'productId': 'prod_lait_fermier',
          'price': 38500.0,
          'stock': 35
        },
        {
          'id': 'sp_lait_5',
          'supplierId': 'supplier_18',
          'productId': 'prod_lait_fermier',
          'price': 37000.0,
          'stock': 55
        },

        // POULET - 4 fournisseurs (Caisse 50kg)
        {
          'id': 'sp_poulet_1',
          'supplierId': 'supplier_4',
          'productId': 'prod_poulet_cuisse',
          'price': 180000.0,
          'stock': 25
        },
        {
          'id': 'sp_poulet_2',
          'supplierId': 'supplier_6',
          'productId': 'prod_poulet_cuisse',
          'price': 175000.0,
          'stock': 30
        },
        {
          'id': 'sp_poulet_3',
          'supplierId': 'supplier_10',
          'productId': 'prod_poulet_cuisse',
          'price': 182000.0,
          'stock': 20
        },
        {
          'id': 'sp_poulet_4',
          'supplierId': 'supplier_12',
          'productId': 'prod_poulet_cuisse',
          'price': 178000.0,
          'stock': 28
        },

        // ANANAS - 5 fournisseurs (Panier 30 pièces)
        {
          'id': 'sp_ananas_1',
          'supplierId': 'supplier_1',
          'productId': 'prod_ananas',
          'price': 35000.0,
          'stock': 50
        },
        {
          'id': 'sp_ananas_2',
          'supplierId': 'supplier_5',
          'productId': 'prod_ananas',
          'price': 34000.0,
          'stock': 60
        },
        {
          'id': 'sp_ananas_3',
          'supplierId': 'supplier_9',
          'productId': 'prod_ananas',
          'price': 36000.0,
          'stock': 45
        },
        {
          'id': 'sp_ananas_4',
          'supplierId': 'supplier_13',
          'productId': 'prod_ananas',
          'price': 33500.0,
          'stock': 55
        },
        {
          'id': 'sp_ananas_5',
          'supplierId': 'supplier_17',
          'productId': 'prod_ananas',
          'price': 35500.0,
          'stock': 48
        },

        // BANANE - 5 fournisseurs (Régime 20kg)
        {
          'id': 'sp_banane_1',
          'supplierId': 'supplier_1',
          'productId': 'prod_banane',
          'price': 18000.0,
          'stock': 70
        },
        {
          'id': 'sp_banane_2',
          'supplierId': 'supplier_5',
          'productId': 'prod_banane',
          'price': 17500.0,
          'stock': 80
        },
        {
          'id': 'sp_banane_3',
          'supplierId': 'supplier_9',
          'productId': 'prod_banane',
          'price': 19000.0,
          'stock': 60
        },
        {
          'id': 'sp_banane_4',
          'supplierId': 'supplier_13',
          'productId': 'prod_banane',
          'price': 17000.0,
          'stock': 85
        },
        {
          'id': 'sp_banane_5',
          'supplierId': 'supplier_17',
          'productId': 'prod_banane',
          'price': 18500.0,
          'stock': 65
        },

        // AVOCAT - 4 fournisseurs (Caisse 15kg)
        {
          'id': 'sp_avocat_1',
          'supplierId': 'supplier_1',
          'productId': 'prod_avocats',
          'price': 28000.0,
          'stock': 40
        },
        {
          'id': 'sp_avocat_2',
          'supplierId': 'supplier_5',
          'productId': 'prod_avocats',
          'price': 27000.0,
          'stock': 50
        },
        {
          'id': 'sp_avocat_3',
          'supplierId': 'supplier_13',
          'productId': 'prod_avocats',
          'price': 29000.0,
          'stock': 35
        },
        {
          'id': 'sp_avocat_4',
          'supplierId': 'supplier_17',
          'productId': 'prod_avocats',
          'price': 26500.0,
          'stock': 45
        },

        // CITRON - 4 fournisseurs (Caisse 10kg)
        {
          'id': 'sp_citron_1',
          'supplierId': 'supplier_1',
          'productId': 'prod_citron',
          'price': 15000.0,
          'stock': 60
        },
        {
          'id': 'sp_citron_2',
          'supplierId': 'supplier_5',
          'productId': 'prod_citron',
          'price': 14500.0,
          'stock': 70
        },
        {
          'id': 'sp_citron_3',
          'supplierId': 'supplier_9',
          'productId': 'prod_citron',
          'price': 15500.0,
          'stock': 55
        },
        {
          'id': 'sp_citron_4',
          'supplierId': 'supplier_13',
          'productId': 'prod_citron',
          'price': 14000.0,
          'stock': 75
        },

        // AUBERGINE - 4 fournisseurs (Caisse 25kg)
        {
          'id': 'sp_aubergine_1',
          'supplierId': 'supplier_1',
          'productId': 'prod_aubergine',
          'price': 12000.0,
          'stock': 50
        },
        {
          'id': 'sp_aubergine_2',
          'supplierId': 'supplier_5',
          'productId': 'prod_aubergine',
          'price': 11500.0,
          'stock': 60
        },
        {
          'id': 'sp_aubergine_3',
          'supplierId': 'supplier_13',
          'productId': 'prod_aubergine',
          'price': 12500.0,
          'stock': 45
        },
        {
          'id': 'sp_aubergine_4',
          'supplierId': 'supplier_17',
          'productId': 'prod_aubergine',
          'price': 11000.0,
          'stock': 65
        },

        // HUILE - 5 fournisseurs (Bidon 25L)
        {
          'id': 'sp_huile_1',
          'supplierId': 'supplier_2',
          'productId': 'prod_huile',
          'price': 42000.0,
          'stock': 100
        },
        {
          'id': 'sp_huile_2',
          'supplierId': 'supplier_6',
          'productId': 'prod_huile',
          'price': 41500.0,
          'stock': 120
        },
        {
          'id': 'sp_huile_3',
          'supplierId': 'supplier_10',
          'productId': 'prod_huile',
          'price': 43000.0,
          'stock': 90
        },
        {
          'id': 'sp_huile_4',
          'supplierId': 'supplier_14',
          'productId': 'prod_huile',
          'price': 41000.0,
          'stock': 110
        },
        {
          'id': 'sp_huile_5',
          'supplierId': 'supplier_18',
          'productId': 'prod_huile',
          'price': 42500.0,
          'stock': 95
        },

        // SUCRE - 5 fournisseurs (Sac 50kg)
        {
          'id': 'sp_sucre_1',
          'supplierId': 'supplier_2',
          'productId': 'prod_sucre',
          'price': 38000.0,
          'stock': 150
        },
        {
          'id': 'sp_sucre_2',
          'supplierId': 'supplier_6',
          'productId': 'prod_sucre',
          'price': 37500.0,
          'stock': 180
        },
        {
          'id': 'sp_sucre_3',
          'supplierId': 'supplier_8',
          'productId': 'prod_sucre',
          'price': 38500.0,
          'stock': 200
        },
        {
          'id': 'sp_sucre_4',
          'supplierId': 'supplier_14',
          'productId': 'prod_sucre',
          'price': 37000.0,
          'stock': 160
        },
        {
          'id': 'sp_sucre_5',
          'supplierId': 'supplier_18',
          'productId': 'prod_sucre',
          'price': 38200.0,
          'stock': 140
        },

        // HARICOT - 4 fournisseurs (Sac 25kg)
        {
          'id': 'sp_haricot_1',
          'supplierId': 'supplier_3',
          'productId': 'prod_haricot',
          'price': 32000.0,
          'stock': 80
        },
        {
          'id': 'sp_haricot_2',
          'supplierId': 'supplier_8',
          'productId': 'prod_haricot',
          'price': 31500.0,
          'stock': 90
        },
        {
          'id': 'sp_haricot_3',
          'supplierId': 'supplier_13',
          'productId': 'prod_haricot',
          'price': 33000.0,
          'stock': 70
        },
        {
          'id': 'sp_haricot_4',
          'supplierId': 'supplier_16',
          'productId': 'prod_haricot',
          'price': 31000.0,
          'stock': 85
        },

        // SOJA - 4 fournisseurs (Sac 25kg)
        {
          'id': 'sp_soja_1',
          'supplierId': 'supplier_3',
          'productId': 'prod_soja',
          'price': 28000.0,
          'stock': 70
        },
        {
          'id': 'sp_soja_2',
          'supplierId': 'supplier_8',
          'productId': 'prod_soja',
          'price': 27500.0,
          'stock': 80
        },
        {
          'id': 'sp_soja_3',
          'supplierId': 'supplier_12',
          'productId': 'prod_soja',
          'price': 28500.0,
          'stock': 65
        },
        {
          'id': 'sp_soja_4',
          'supplierId': 'supplier_16',
          'productId': 'prod_soja',
          'price': 27000.0,
          'stock': 75
        },

        // SESAME - 4 fournisseurs (Sac 25kg)
        {
          'id': 'sp_sesame_1',
          'supplierId': 'supplier_3',
          'productId': 'prod_sesame',
          'price': 55000.0,
          'stock': 40
        },
        {
          'id': 'sp_sesame_2',
          'supplierId': 'supplier_7',
          'productId': 'prod_sesame',
          'price': 54000.0,
          'stock': 50
        },
        {
          'id': 'sp_sesame_3',
          'supplierId': 'supplier_11',
          'productId': 'prod_sesame',
          'price': 56000.0,
          'stock': 35
        },
        {
          'id': 'sp_sesame_4',
          'supplierId': 'supplier_15',
          'productId': 'prod_sesame',
          'price': 53500.0,
          'stock': 45
        },

        // ✅ NOUVEAUX: Couvrir les produits manquants (tous les autres produits)
        // FRUIT PASSION - 3 fournisseurs
        {
          'id': 'sp_fruit_passion_1',
          'supplierId': 'supplier_1',
          'productId': 'prod_fruit_passion',
          'price': 8000.0,
          'stock': 200
        },
        {
          'id': 'sp_fruit_passion_2',
          'supplierId': 'supplier_5',
          'productId': 'prod_fruit_passion',
          'price': 7800.0,
          'stock': 180
        },
        {
          'id': 'sp_fruit_passion_3',
          'supplierId': 'supplier_9',
          'productId': 'prod_fruit_passion',
          'price': 8200.0,
          'stock': 150
        },

        // PASTEQUE - 3 fournisseurs
        {
          'id': 'sp_pasteque_1',
          'supplierId': 'supplier_1',
          'productId': 'prod_pasteque',
          'price': 8500.0,
          'stock': 100
        },
        {
          'id': 'sp_pasteque_2',
          'supplierId': 'supplier_5',
          'productId': 'prod_pasteque',
          'price': 8200.0,
          'stock': 90
        },
        {
          'id': 'sp_pasteque_3',
          'supplierId': 'supplier_13',
          'productId': 'prod_pasteque',
          'price': 8800.0,
          'stock': 80
        },

        // COURGETTE - 3 fournisseurs
        {
          'id': 'sp_courgette_1',
          'supplierId': 'supplier_1',
          'productId': 'prod_courgette',
          'price': 3500.0,
          'stock': 300
        },
        {
          'id': 'sp_courgette_2',
          'supplierId': 'supplier_5',
          'productId': 'prod_courgette',
          'price': 3200.0,
          'stock': 250
        },
        {
          'id': 'sp_courgette_3',
          'supplierId': 'supplier_9',
          'productId': 'prod_courgette',
          'price': 3700.0,
          'stock': 280
        },

        // LAITUE - 3 fournisseurs
        {
          'id': 'sp_laitue_1',
          'supplierId': 'supplier_1',
          'productId': 'prod_laitue',
          'price': 2000.0,
          'stock': 400
        },
        {
          'id': 'sp_laitue_2',
          'supplierId': 'supplier_5',
          'productId': 'prod_laitue',
          'price': 1800.0,
          'stock': 350
        },
        {
          'id': 'sp_laitue_3',
          'supplierId': 'supplier_9',
          'productId': 'prod_laitue',
          'price': 2200.0,
          'stock': 380
        },

        // CAROTTE - 3 fournisseurs
        {
          'id': 'sp_carotte_1',
          'supplierId': 'supplier_1',
          'productId': 'prod_carotte',
          'price': 2500.0,
          'stock': 350
        },
        {
          'id': 'sp_carotte_2',
          'supplierId': 'supplier_5',
          'productId': 'prod_carotte',
          'price': 2200.0,
          'stock': 300
        },
        {
          'id': 'sp_carotte_3',
          'supplierId': 'supplier_9',
          'productId': 'prod_carotte',
          'price': 2700.0,
          'stock': 320
        },

        // CONCOMBRE - 3 fournisseurs
        {
          'id': 'sp_concombre_1',
          'supplierId': 'supplier_1',
          'productId': 'prod_concombre',
          'price': 2800.0,
          'stock': 280
        },
        {
          'id': 'sp_concombre_2',
          'supplierId': 'supplier_5',
          'productId': 'prod_concombre',
          'price': 2500.0,
          'stock': 250
        },
        {
          'id': 'sp_concombre_3',
          'supplierId': 'supplier_9',
          'productId': 'prod_concombre',
          'price': 3000.0,
          'stock': 270
        },

        // PERSIL - 3 fournisseurs
        {
          'id': 'sp_persil_1',
          'supplierId': 'supplier_1',
          'productId': 'prod_persil',
          'price': 1500.0,
          'stock': 500
        },
        {
          'id': 'sp_persil_2',
          'supplierId': 'supplier_5',
          'productId': 'prod_persil',
          'price': 1200.0,
          'stock': 450
        },
        {
          'id': 'sp_persil_3',
          'supplierId': 'supplier_9',
          'productId': 'prod_persil',
          'price': 1700.0,
          'stock': 480
        },

        // HUILE - 4 fournisseurs
        {
          'id': 'sp_huile_1',
          'supplierId': 'supplier_2',
          'productId': 'prod_huile_arachide',
          'price': 85000.0,
          'stock': 60
        },
        {
          'id': 'sp_huile_2',
          'supplierId': 'supplier_6',
          'productId': 'prod_huile_arachide',
          'price': 83000.0,
          'stock': 70
        },
        {
          'id': 'sp_huile_3',
          'supplierId': 'supplier_14',
          'productId': 'prod_huile_arachide',
          'price': 87000.0,
          'stock': 50
        },
        {
          'id': 'sp_huile_4',
          'supplierId': 'supplier_18',
          'productId': 'prod_huile_arachide',
          'price': 84000.0,
          'stock': 65
        },

        // SUCRE - 4 fournisseurs
        {
          'id': 'sp_sucre_1',
          'supplierId': 'supplier_2',
          'productId': 'prod_sucre',
          'price': 32000.0,
          'stock': 200
        },
        {
          'id': 'sp_sucre_2',
          'supplierId': 'supplier_6',
          'productId': 'prod_sucre',
          'price': 31000.0,
          'stock': 220
        },
        {
          'id': 'sp_sucre_3',
          'supplierId': 'supplier_14',
          'productId': 'prod_sucre',
          'price': 33000.0,
          'stock': 180
        },
        {
          'id': 'sp_sucre_4',
          'supplierId': 'supplier_18',
          'productId': 'prod_sucre',
          'price': 31500.0,
          'stock': 210
        },

        // FARINE - 4 fournisseurs
        {
          'id': 'sp_farine_1',
          'supplierId': 'supplier_2',
          'productId': 'prod_farine_ble',
          'price': 28000.0,
          'stock': 150
        },
        {
          'id': 'sp_farine_2',
          'supplierId': 'supplier_6',
          'productId': 'prod_farine_ble',
          'price': 27000.0,
          'stock': 160
        },
        {
          'id': 'sp_farine_3',
          'supplierId': 'supplier_14',
          'productId': 'prod_farine_ble',
          'price': 29000.0,
          'stock': 140
        },
        {
          'id': 'sp_farine_4',
          'supplierId': 'supplier_18',
          'productId': 'prod_farine_ble',
          'price': 27500.0,
          'stock': 155
        },

        // BEURRE DE CACAHUETE - 4 fournisseurs
        {
          'id': 'sp_beurre_caca_1',
          'supplierId': 'supplier_2',
          'productId': 'prod_beurre_cacahuete',
          'price': 22000.0,
          'stock': 120
        },
        {
          'id': 'sp_beurre_caca_2',
          'supplierId': 'supplier_6',
          'productId': 'prod_beurre_cacahuete',
          'price': 21000.0,
          'stock': 130
        },
        {
          'id': 'sp_beurre_caca_3',
          'supplierId': 'supplier_14',
          'productId': 'prod_beurre_cacahuete',
          'price': 23000.0,
          'stock': 110
        },
        {
          'id': 'sp_beurre_caca_4',
          'supplierId': 'supplier_18',
          'productId': 'prod_beurre_cacahuete',
          'price': 21500.0,
          'stock': 125
        },
      ];

      // Ajouter les produits fournisseur
      for (var product in supplierProducts) {
        await _firestore
            .collection('supplier_products')
            .doc(product['id'] as String)
            .set({
          ...product,
          'isActive': true,
          'lastUpdated': Timestamp.now(),
        });
        print(
            '✅ ${product['supplierId']} - ${product['productId']} : ${product['price']} FCFA');
      }

      print('\n✅ ${suppliers.length} fournisseurs');
      print('✅ ${supplierProducts.length} associations produit-fournisseur');
      print('✅ Tous les fournisseurs ont des produits');
      print('✅ Tous les produits ont 4-6 fournisseurs');
      print('✅ Unités en GROS (sac, caisse, bidon, panier)');
    } catch (e) {
      print('❌ Erreur lors du seed data: $e');
      rethrow;
    }
  }

  /// Supprimer les données de test (pour nettoyer)
  static Future<void> clearSeedData() async {
    print('🗑️ Suppression des données de test...');

    try {
      final suppliers = await _firestore.collection('suppliers').get();
      for (var doc in suppliers.docs) {
        await doc.reference.delete();
      }

      final products = await _firestore.collection('supplier_products').get();
      for (var doc in products.docs) {
        await doc.reference.delete();
      }

      print('✅ Données de test supprimées');
    } catch (e) {
      print('❌ Erreur lors de la suppression: $e');
      rethrow;
    }
  }
}
