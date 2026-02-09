import 'package:flutter/material.dart';
import '../../config/theme.dart';

/// Écran de sélection du rôle utilisateur
/// Consommateur ou Fournisseur
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    print('👤 RoleSelectionScreen affiché');

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const SizedBox(height: 40),

              // Logo
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Icon(
                  Icons.shopping_cart_outlined,
                  size: 50,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),

              // Titre
              const Text(
                'Bienvenue !',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 12),

              // Sous-titre
              Text(
                'Choisissez votre profil pour continuer',
                style: TextStyle(
                  fontSize: 16,
                  color: AppTheme.textDark.withOpacity(0.6),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 60),

              // Carte Consommateur
              _RoleCard(
                icon: Icons.person_outline,
                title: 'Consommateur',
                description:
                    'Je veux comparer les prix et trouver les meilleurs fournisseurs',
                color: AppTheme.primaryColor,
                onTap: () {
                  print('👤 Rôle sélectionné: Consommateur');
                  Navigator.of(
                    context,
                  ).pushNamed('/auth-entry', arguments: {'role': 'consumer'});
                },
              ),
              const SizedBox(height: 20),

              // Carte Fournisseur
              _RoleCard(
                icon: Icons.store_outlined,
                title: 'Fournisseur',
                description: 'Je veux gérer mes produits et mes prix',
                color: Colors.green.shade600,
                onTap: () {
                  print('🏪 Rôle sélectionné: Fournisseur');
                  Navigator.of(
                    context,
                  ).pushNamed('/auth-entry', arguments: {'role': 'supplier'});
                },
              ),

              const Spacer(),

              // Texte légal
              Text(
                'En continuant, vous acceptez nos conditions d\'utilisation',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.textDark.withOpacity(0.5),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

/// Widget carte de sélection de rôle
class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3), width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icône
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, size: 35, color: color),
            ),
            const SizedBox(width: 20),

            // Texte
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textDark.withOpacity(0.6),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            // Flèche
            Icon(Icons.arrow_forward_ios, color: color, size: 20),
          ],
        ),
      ),
    );
  }
}
