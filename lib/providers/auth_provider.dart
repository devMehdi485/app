import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  // Variables d'état (simples et claires)
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;
  String? get userRole => _currentUser?.role;

  // Écouter les changements d'authentification
  void listenToAuthChanges() {
    print('👂 Écoute des changements auth...');

    _authService.authStateChanges.listen((User? user) async {
      if (user != null) {
        print('✅ Utilisateur connecté: ${user.uid}');
        await loadUserData(user.uid);
      } else {
        print('❌ Utilisateur déconnecté');
        _currentUser = null;
        notifyListeners();
      }
    });
  }

  // Charger les données utilisateur
  Future<void> loadUserData(String uid) async {
    print('📥 Chargement données utilisateur: $uid');

    _isLoading = true;
    notifyListeners();

    _currentUser = await _authService.getUserData(uid);

    _isLoading = false;
    notifyListeners();

    if (_currentUser != null) {
      print('✅ Données chargées: ${_currentUser!.name}');
    } else {
      print('❌ Erreur chargement données');
    }
  }

  // INSCRIPTION
  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String role,
    Map<String, dynamic>? location,
  }) async {
    print('📝 Inscription: $email');

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    String? error = await _authService.signUp(
      email: email,
      password: password,
      name: name,
      phone: phone,
      role: role,
      location: location,
    );

    if (error == null) {
      // Inscrip réussie, se connecter automatiquement
      print('✅ Création compte réussie, connexion automatique...');
      String? loginError = await _authService.signIn(
        email: email,
        password: password,
      );

      if (loginError == null) {
        // Connexion réussie, charger les données
        final uid = _authService.currentUserId;
        if (uid != null) {
          await loadUserData(uid);
        }

        print('✅ Inscription et connexion réussies');
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        print('❌ Erreur lors de la connexion après inscription: $loginError');
        _errorMessage = loginError;
        notifyListeners();
        return false;
      }
    } else {
      print('❌ Erreur inscription: $error');
      _errorMessage = error;
      notifyListeners();
      return false;
    }
  }

  // CONNEXION
  Future<bool> signIn({required String email, required String password}) async {
    print('🔐 Connexion: $email');

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    String? error = await _authService.signIn(email: email, password: password);

    if (error == null) {
      print('✅ Connexion Firebase réussie');

      // 🔥 AJOUT : Charger les données utilisateur depuis Firestore
      final user = _authService.currentUser;
      if (user != null) {
        await loadUserData(user.uid);
        print('✅ Données utilisateur chargées');

        // 🏪 Si supplier, créer le profil s'il n'existe pas
        if (_currentUser?.currentRole == 'supplier') {
          print('🏪 Vérification profil supplier...');
          await _authService.ensureSupplierProfileExists(
            user.uid,
            _currentUser!.name,
            _currentUser!.email,
            _currentUser!.phone,
            location: _currentUser!.location?.toMap(),
          );
        }
      } else {
        print('❌ Utilisateur Firebase introuvable');
        _errorMessage = "Erreur lors de la récupération des données";
        _isLoading = false;
        notifyListeners();
        return false;
      }

      _errorMessage = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      print('❌ Erreur connexion: $error');
      _errorMessage = error;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // DÉCONNEXION
  Future<void> signOut() async {
    print('👋 Déconnexion...');

    await _authService.signOut();
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();

    print('✅ Déconnexion terminée');
  }

  // Effacer le message d'erreur
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
