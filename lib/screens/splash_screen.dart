import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../services/database_service.dart';
import '../providers/auth_provider.dart';

/// Écran de démarrage (Splash Screen)
/// Affiche le logo pendant 2 secondes puis redirige vers onboarding ou home
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    print('🚀 SplashScreen initialisé');

    // Animation du logo
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );

    _animationController.forward();

    // Navigation après 2.5 secondes
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    await Future.delayed(const Duration(milliseconds: 2500));

    if (!mounted) return;

    try {
      // Initialiser la base de données avec seed data si vide (option 'forceReseed' dans prefs)
      final prefs = await SharedPreferences.getInstance();
      final forceReseed = prefs.getBool('forceReseed') ?? false;
      final db = DatabaseService();
      await db.initializeSeedData(force: forceReseed);

      // Si un reseed a été forcé, réinitialiser le flag pour éviter de reseed à chaque démarrage
      if (forceReseed) {
        await prefs.setBool('forceReseed', false);
        print("ℹ️ 'forceReseed' réinitialisé à false après le reseed.");
      }

      // ✅ NOUVEAU: Vérifier si l'utilisateur est déjà connecté
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.isAuthenticated && authProvider.currentUser != null) {
        print('✅ Utilisateur déjà connecté: ${authProvider.currentUser!.name}');
        print('🎯 Rôle: ${authProvider.currentUser!.currentRole}');

        // Rediriger selon le rôle
        if (!mounted) return;
        if (authProvider.currentUser!.currentRole == 'supplier') {
          print('➡️ Navigation Supplier → Dashboard');
          Navigator.of(context).pushReplacementNamed('/supplier/dashboard');
        } else {
          print('➡️ Navigation Consumer → Home');
          Navigator.of(context).pushReplacementNamed('/consumer/home');
        }
        return;
      }

      // Sinon, vérifier onboarding
      final hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;
      print('📱 hasSeenOnboarding: $hasSeenOnboarding');

      if (!mounted) return;

      if (hasSeenOnboarding) {
        // Aller directement à la sélection de rôle
        print('➡️ Navigation vers RoleSelection');
        Navigator.of(context).pushReplacementNamed('/role-selection');
      } else {
        // Afficher l'onboarding
        print('➡️ Navigation vers Onboarding');
        Navigator.of(context).pushReplacementNamed('/onboarding');
      }
    } catch (e) {
      print('❌ Erreur navigation: $e');
      // En cas d'erreur, aller vers onboarding
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/onboarding');
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryColor,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo (icône temporaire en attendant l'asset)
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.shopping_cart_outlined,
                    size: 60,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: 24),

                // Nom de l'app
                const Text(
                  'Comparateur Prix',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),

                // Sous-titre
                Text(
                  'Ouagadougou',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.9),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 50),

                // Indicateur de chargement
                const SizedBox(
                  width: 30,
                  height: 30,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.white,
                    ),
                    strokeWidth: 3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
