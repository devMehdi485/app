import 'package:flutter/material.dart';
import '../config/theme.dart';

/// 📭 Widget pour les états vides réutilisable
/// Affiche icône, message et action optionnelle
class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onActionPressed;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.message,
    this.subtitle,
    this.actionLabel,
    this.onActionPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icône
            Icon(
              icon,
              size: 80,
              color: AppTheme.textLight.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 24),

            // Message principal
            Text(
              message,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
              textAlign: TextAlign.center,
            ),

            // Sous-titre optionnel
            if (subtitle != null) ...[
              const SizedBox(height: 12),
              Text(
                subtitle!,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textLight,
                ),
                textAlign: TextAlign.center,
              ),
            ],

            // Bouton d'action optionnel
            if (actionLabel != null && onActionPressed != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onActionPressed,
                icon: const Icon(Icons.add),
                label: Text(actionLabel!),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryOrange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Collection d'états vides prédéfinis
class EmptyStates {
  // Panier vide
  static Widget emptyCart({VoidCallback? onShopNow}) {
    return EmptyStateWidget(
      icon: Icons.shopping_cart_outlined,
      message: 'Votre panier est vide',
      subtitle: 'Ajoutez des produits pour commencer vos achats',
      actionLabel: 'Commencer mes achats',
      onActionPressed: onShopNow,
    );
  }

  // Pas de produits
  static Widget noProducts({VoidCallback? onAddProduct}) {
    return EmptyStateWidget(
      icon: Icons.inventory_2_outlined,
      message: 'Aucun produit',
      subtitle: 'Commencez par ajouter vos premiers produits',
      actionLabel: 'Ajouter un produit',
      onActionPressed: onAddProduct,
    );
  }

  // Pas de résultats de recherche
  static Widget noSearchResults({String? query}) {
    return EmptyStateWidget(
      icon: Icons.search_off,
      message: 'Aucun résultat',
      subtitle: query != null
          ? 'Aucun résultat pour "$query"'
          : 'Essayez avec un autre terme de recherche',
    );
  }

  // Pas de fournisseurs
  static Widget noSuppliers() {
    return const EmptyStateWidget(
      icon: Icons.store_outlined,
      message: 'Aucun fournisseur',
      subtitle: 'Aucun fournisseur disponible dans votre zone',
    );
  }

  // Erreur réseau
  static Widget networkError({VoidCallback? onRetry}) {
    return EmptyStateWidget(
      icon: Icons.wifi_off,
      message: 'Pas de connexion',
      subtitle: 'Vérifiez votre connexion internet',
      actionLabel: 'Réessayer',
      onActionPressed: onRetry,
    );
  }

  // Erreur générique
  static Widget error({String? message, VoidCallback? onRetry}) {
    return EmptyStateWidget(
      icon: Icons.error_outline,
      message: 'Une erreur est survenue',
      subtitle: message,
      actionLabel: onRetry != null ? 'Réessayer' : null,
      onActionPressed: onRetry,
    );
  }

  // Permission refusée
  static Widget permissionDenied({
    required String permission,
    VoidCallback? onOpenSettings,
  }) {
    return EmptyStateWidget(
      icon: Icons.block,
      message: 'Permission refusée',
      subtitle: 'L\'accès à $permission est requis pour cette fonctionnalité',
      actionLabel: 'Ouvrir les paramètres',
      onActionPressed: onOpenSettings,
    );
  }
}
