import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// 🔥 TEST FIREBASE
/// Ce fichier teste la connexion à Firebase
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  print('🚀 Démarrage test Firebase...');

  // Initialisation Firebase
  bool firebaseOK = false;
  String firebaseStatus = 'Non initialisé';

  try {
    await Firebase.initializeApp();
    firebaseOK = true;
    firebaseStatus = '✅ Firebase connecté !';
    print(firebaseStatus);
  } catch (e) {
    firebaseStatus = '❌ Erreur Firebase: $e';
    print(firebaseStatus);
  }

  runApp(TestFirebaseApp(
    firebaseOK: firebaseOK,
    firebaseStatus: firebaseStatus,
  ));
}

class TestFirebaseApp extends StatelessWidget {
  final bool firebaseOK;
  final String firebaseStatus;

  const TestFirebaseApp({
    super.key,
    required this.firebaseOK,
    required this.firebaseStatus,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TestFirebaseScreen(
        firebaseOK: firebaseOK,
        firebaseStatus: firebaseStatus,
      ),
    );
  }
}

class TestFirebaseScreen extends StatefulWidget {
  final bool firebaseOK;
  final String firebaseStatus;

  const TestFirebaseScreen({
    super.key,
    required this.firebaseOK,
    required this.firebaseStatus,
  });

  @override
  State<TestFirebaseScreen> createState() => _TestFirebaseScreenState();
}

class _TestFirebaseScreenState extends State<TestFirebaseScreen> {
  bool isTesting = false;
  String testResult = '';

  /// Test d'écriture dans Firestore
  Future<void> _testFirestoreWrite() async {
    print('📝 Test écriture Firestore...');

    setState(() {
      isTesting = true;
      testResult = 'Test en cours...';
    });

    try {
      await FirebaseFirestore.instance
          .collection('test')
          .doc('test_${DateTime.now().millisecondsSinceEpoch}')
          .set({
        'timestamp': FieldValue.serverTimestamp(),
        'message': 'Test depuis Flutter',
        'device': 'Android',
      });

      setState(() {
        testResult = '✅ Écriture réussie !';
        isTesting = false;
      });

      print('✅ Test écriture OK');
    } catch (e) {
      setState(() {
        testResult = '❌ Erreur: $e';
        isTesting = false;
      });

      print('❌ Erreur écriture: $e');
    }
  }

  /// Test de lecture dans Firestore
  Future<void> _testFirestoreRead() async {
    print('📖 Test lecture Firestore...');

    setState(() {
      isTesting = true;
      testResult = 'Lecture en cours...';
    });

    try {
      final snapshot =
          await FirebaseFirestore.instance.collection('test').limit(5).get();

      setState(() {
        testResult = '✅ ${snapshot.docs.length} documents lus';
        isTesting = false;
      });

      print('✅ Test lecture OK: ${snapshot.docs.length} docs');
    } catch (e) {
      setState(() {
        testResult = '❌ Erreur: $e';
        isTesting = false;
      });

      print('❌ Erreur lecture: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Firebase'),
        backgroundColor: const Color(0xFFFF6B35),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Firebase
            Card(
              color:
                  widget.firebaseOK ? Colors.green.shade50 : Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Icon(
                      widget.firebaseOK ? Icons.check_circle : Icons.error,
                      size: 64,
                      color: widget.firebaseOK ? Colors.green : Colors.red,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.firebaseOK ? 'Firebase OK' : 'Firebase KO',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: widget.firebaseOK ? Colors.green : Colors.red,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.firebaseStatus,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Boutons de test (seulement si Firebase OK)
            if (widget.firebaseOK) ...[
              const Text(
                'Tests Firestore',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              // Bouton Test Écriture
              ElevatedButton.icon(
                onPressed: isTesting ? null : _testFirestoreWrite,
                icon: const Icon(Icons.edit),
                label: const Text('Test Écriture'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B35),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              const SizedBox(height: 12),

              // Bouton Test Lecture
              ElevatedButton.icon(
                onPressed: isTesting ? null : _testFirestoreRead,
                icon: const Icon(Icons.search),
                label: const Text('Test Lecture'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              const SizedBox(height: 24),

              // Résultat du test
              if (testResult.isNotEmpty)
                Card(
                  color: testResult.startsWith('✅')
                      ? Colors.green.shade50
                      : testResult.startsWith('❌')
                          ? Colors.red.shade50
                          : Colors.blue.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        if (isTesting)
                          const CircularProgressIndicator(
                            color: Color(0xFFFF6B35),
                          )
                        else
                          Icon(
                            testResult.startsWith('✅')
                                ? Icons.check_circle
                                : Icons.error,
                            size: 48,
                            color: testResult.startsWith('✅')
                                ? Colors.green
                                : Colors.red,
                          ),
                        const SizedBox(height: 12),
                        Text(
                          testResult,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ] else ...[
              const Card(
                color: Colors.orange,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Icon(Icons.warning, size: 48, color: Colors.white),
                      SizedBox(height: 12),
                      Text(
                        'Firebase n\'est pas configuré',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Suivez le guide FIREBASE_SETUP.md pour configurer Firebase',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),

            // Instructions
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '📋 Checklist Firebase',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildChecklistItem(
                      '1. google-services.json dans android/app/',
                      widget.firebaseOK,
                    ),
                    _buildChecklistItem(
                      '2. Firebase Auth activé',
                      widget.firebaseOK,
                    ),
                    _buildChecklistItem(
                      '3. Firestore Database activé',
                      widget.firebaseOK,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Si Firebase n\'est pas OK, consultez la console pour voir l\'erreur exacte.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChecklistItem(String text, bool checked) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            checked ? Icons.check_box : Icons.check_box_outline_blank,
            color: checked ? Colors.green : Colors.grey,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: checked ? Colors.black : Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
