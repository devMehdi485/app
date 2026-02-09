import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../models/supplier_model.dart';

/// Carte fournisseur réutilisable
/// Affiche photo, nom, distance, rating, livraison
class SupplierCard extends StatelessWidget {
  final SupplierModel supplier;
  final double? distance; // en km
  final VoidCallback? onTap;
  final bool showDistance;

  const SupplierCard({
    super.key,
    required this.supplier,
    this.distance,
    this.onTap,
    this.showDistance = true,
  });

  @override
  Widget build(BuildContext context) {
    print('🏪 SupplierCard: ${supplier.businessName}');

    return GestureDetector(
      onTap: () {
        print('🏪 Fournisseur sélectionné: ${supplier.businessName}');
        onTap?.call();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Photo fournisseur
              _buildSupplierImage(),
              const SizedBox(width: 12),

              // Infos fournisseur
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nom + Badge vérifié
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            supplier.businessName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (supplier.verified)
                          const Icon(
                            Icons.verified,
                            size: 18,
                            color: AppTheme.primaryColor,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Description
                    if (supplier.description.isNotEmpty)
                      Text(
                        supplier.description,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textDark.withValues(alpha: 0.6),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 8),

                    // Distance + Livraison + Produits
                    Row(
                      children: [
                        // Distance
                        if (showDistance && distance != null) ...[
                          const Icon(
                            Icons.location_on,
                            size: 14,
                            color: AppTheme.primaryColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${distance!.toStringAsFixed(1)} km',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textDark.withValues(alpha: 0.7),
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],

                        // Livraison
                        if (supplier.hasDelivery) ...[
                          Icon(
                            Icons.delivery_dining,
                            size: 14,
                            color: Colors.green.shade600,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Livraison',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green.shade600,
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],

                        // Nombre de produits
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 14,
                          color: AppTheme.textDark.withValues(alpha: 0.5),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${supplier.totalProducts} produits',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textDark.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Flèche
              Icon(
                Icons.chevron_right,
                color: AppTheme.textDark.withValues(alpha: 0.3),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSupplierImage() {
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: _buildPlaceholder(),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return const Icon(Icons.store, size: 35, color: AppTheme.primaryColor);
  }
}

/// Mini carte fournisseur (pour liste compacte)
class CompactSupplierCard extends StatelessWidget {
  final SupplierModel supplier;
  final VoidCallback? onTap;

  const CompactSupplierCard({super.key, required this.supplier, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            // Photo mini
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.store,
                  size: 20, color: AppTheme.primaryColor),
            ),
            const SizedBox(width: 10),

            // Nom
            Expanded(
              child: Text(
                supplier.businessName,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDark,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // Badge vérifié
            if (supplier.verified)
              const Icon(
                Icons.verified,
                size: 16,
                color: AppTheme.primaryColor,
              ),
          ],
        ),
      ),
    );
  }
}
