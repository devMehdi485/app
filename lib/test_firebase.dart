import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const TestApp());
}

class TestApp extends StatelessWidget {
  const TestApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Test Firebase')),
        body: Center(
          child: ElevatedButton(
            onPressed: () async {
              try {
                print('🔥 Test connexion Firestore...');
                await FirebaseFirestore.instance
                    .collection('test')
                    .doc('test')
                    .set({'timestamp': FieldValue.serverTimestamp()});
                print('✅ Firebase fonctionne !');
              } catch (e) {
                print('❌ Erreur Firebase : $e');
              }
            },
            child: const Text('Tester Firebase'),
          ),
        ),
      ),
    );
  }
}
