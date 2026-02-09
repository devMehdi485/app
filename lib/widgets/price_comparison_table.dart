import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../config/constants.dart';

class PriceComparisonTable extends StatelessWidget {
  final List<Map<String, dynamic>> pricesData;
  final Function(String supplierId)? onSupplierTap;

  const PriceComparisonTable({
    super.key,
    required this.pricesData,
    this.onSupplierTap,
  });

  @override
  Widget build(BuildContext context) {
    if (pricesData.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Icon(
                Icons.shopping_bag_outlined,
                size: 64,
                color: AppTheme.textLight.withOpacity(0.5),
              ),
              const SizedBox(height: 16),
              const Text(
                'Aucun fournisseur pour ce produit',
                style: TextStyle(
                  color: AppTheme.textLight,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        // En-tête moderne avec gradient
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppTheme.primaryOrange,
                AppTheme.primaryOrange.withOpacity(0.8),
              ],
            ),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryOrange.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  'Fournisseur',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'Prix',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    letterSpacing: 0.3,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'Stock',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    letterSpacing: 0.3,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ),

        // Lignes de données modernisées
        ...pricesData.asMap().entries.map((entry) {
          int index = entry.key;
          var data = entry.value;

          bool isLast = index == pricesData.length - 1;
          bool isCheapest = index == 0; // Déjà trié par prix

          return InkWell(
            onTap: onSupplierTap != null
                ? () {
                    onSupplierTap!(data['supplier'].id);
                    // Feedback visuel
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            const Icon(Icons.map,
                                color: Colors.white, size: 20),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Voir ${data['supplier'].businessName} sur la carte',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                        backgroundColor: AppTheme.primaryOrange,
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    );
                  }
                : null,
            borderRadius: isLast
                ? const BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  )
                : null,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                gradient: isCheapest
                    ? LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          AppTheme.successGreen.withOpacity(0.12),
                          AppTheme.successGreen.withOpacity(0.05),
                        ],
                      )
                    : null,
                color: isCheapest ? null : Colors.white,
                border: Border(
                  bottom: BorderSide(
                    color: AppTheme.textLight.withOpacity(0.15),
                    width: isLast ? 0 : 1,
                  ),
                  left: isCheapest
                      ? BorderSide(
                          color: AppTheme.successGreen,
                          width: 3,
                        )
                      : BorderSide.none,
                ),
                borderRadius: isLast
                    ? const BorderRadius.only(
                        bottomLeft: Radius.circular(16),
                        bottomRight: Radius.circular(16),
                      )
                    : null,
              ),
              child: Row(
                children: [
                  // Fournisseur
                  Expanded(
                    flex: 3,
                    child: Row(
                      children: [
                        // Badge meilleur prix
                        if (isCheapest)
                          Container(
                            padding: const EdgeInsets.all(6),
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                              color: AppTheme.successGreen,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.successGreen.withOpacity(0.3),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.emoji_events,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data['supplier'].businessName,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isCheapest
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: AppTheme.textDark,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              if (data['supplier'].verified)
                                Row(
                                  children: [
                                    Icon(
                                      Icons.verified,
                                      size: 13,
                                      color: isCheapest
                                          ? AppTheme.successGreen
                                          : AppTheme.primaryOrange,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Vérifié',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isCheapest
                                            ? AppTheme.successGreen
                                            : AppTheme.primaryOrange,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Prix
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        Text(
                          AppConstants.formatPrice(data['price'].price),
                          style: TextStyle(
                            fontSize: isCheapest ? 16 : 15,
                            fontWeight: FontWeight.w800,
                            color: isCheapest
                                ? AppTheme.successGreen
                                : AppTheme.primaryOrange,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (isCheapest)
                          Container(
                            margin: const EdgeInsets.only(top: 2),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.successGreen,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'MEILLEUR',
                              style: TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Stock
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${data['stock']} unités',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textDark.withOpacity(0.7),
                          ),
                          textAlign: TextAlign.right,
                        ),
                        const SizedBox(height: 2),
                        Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color:
                                _getStockColor(data['stock']).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: _getStockLevel(data['stock']),
                            child: Container(
                              decoration: BoxDecoration(
                                color: _getStockColor(data['stock']),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Color _getStockColor(int stock) {
    if (stock < 20) return Colors.red;
    if (stock < 50) return Colors.orange;
    return AppTheme.successGreen;
  }

  double _getStockLevel(int stock) {
    if (stock < 20) return 0.3;
    if (stock < 50) return 0.6;
    return 1.0;
  }
}
