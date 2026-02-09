import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../widgets/custom_button.dart';

/// Écran de choix : Login ou Signup
/// L'utilisateur choisit s'il a déjà un compte ou non
class AuthEntryScreen extends StatelessWidget {
  final String role; // 'consumer' ou 'supplier'

  const AuthEntryScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 30),

              // Logo
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.shopping_cart_outlined,
                  size: 40,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),

              // Titre
              const Text(
                'Bienvenue !',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),

              // Sous-titre
              Text(
                role == 'consumer'
                    ? 'Connectez-vous ou créez un compte consommateur'
                    : 'Connectez-vous ou créez un compte fournisseur',
                style: TextStyle(
                  fontSize: 13,
                  color: AppTheme.textDark.withOpacity(0.6),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // Icône de statut
              Icon(
                role == 'consumer'
                    ? Icons.person_outline
                    : Icons.store_outlined,
                size: 60,
                color: AppTheme.primaryOrange.withOpacity(0.3),
              ),
              const SizedBox(height: 40),

              // Bouton Connexion
              CustomButton(
                text: 'J\'ai un compte - Connexion',
                onPressed: () async {
                  Navigator.of(context).pushNamed(
                    '/login',
                    arguments: {'role': role},
                  );
                },
                backgroundColor: AppTheme.primaryColor,
              ),
              const SizedBox(height: 16),

              // Bouton Inscription
              CustomButton(
                text: 'Je suis nouveau - Inscription',
                onPressed: () async {
                  Navigator.of(context).pushNamed(
                    '/signup',
                    arguments: {'role': role},
                  );
                },
                backgroundColor: AppTheme.primaryOrange,
              ),
              const SizedBox(height: 32),

              // Bouton retour
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text(
                  'Retour à la sélection du rôle',
                  style: TextStyle(
                    color: AppTheme.textLight,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
