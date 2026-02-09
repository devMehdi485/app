import 'package:flutter/material.dart';
import '../config/theme.dart';

/// Barre de recherche réutilisable
/// Inclut icône de recherche, placeholder et callback
class SearchBarWidget extends StatefulWidget {
  final String hintText;
  final Function(String) onSearch;
  final VoidCallback? onFilterPressed;
  final bool showFilterButton;
  final TextEditingController? controller;

  const SearchBarWidget({
    super.key,
    required this.hintText,
    required this.onSearch,
    this.onFilterPressed,
    this.showFilterButton = false,
    this.controller,
  });

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  late TextEditingController _controller;
  bool _isControllerInternal = false;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _controller = widget.controller!;
      _isControllerInternal = false;
    } else {
      _controller = TextEditingController();
      _isControllerInternal = true;
    }

    print('🔍 SearchBarWidget initialisé');
  }

  @override
  void dispose() {
    // Ne dispose que si le controller est interne
    if (_isControllerInternal) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _clearSearch() {
    print('🗑️ Recherche effacée');
    _controller.clear();
    widget.onSearch('');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Champ de recherche
          Expanded(
            child: TextField(
              controller: _controller,
              onChanged: (value) {
                print('🔍 Recherche: $value');
                widget.onSearch(value);
              },
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: TextStyle(
                  color: AppTheme.textDark.withOpacity(0.5),
                  fontSize: 14,
                ),
                prefixIcon: const Icon(Icons.search, color: AppTheme.primaryColor),
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 20),
                        onPressed: _clearSearch,
                        color: AppTheme.textDark.withOpacity(0.5),
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
          ),

          // Bouton filtre (optionnel)
          if (widget.showFilterButton && widget.onFilterPressed != null) ...[
            Container(width: 1, height: 30, color: Colors.grey.shade300),
            IconButton(
              icon: const Icon(Icons.tune, color: AppTheme.primaryColor),
              onPressed: () {
                print('🎛️ Bouton filtre pressé');
                widget.onFilterPressed!();
              },
              tooltip: 'Filtres',
            ),
          ],
        ],
      ),
    );
  }
}

/// Barre de recherche simple (sans state)
class SimpleSearchBar extends StatelessWidget {
  final String hintText;
  final VoidCallback onTap;

  const SimpleSearchBar({
    super.key,
    required this.hintText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        print('🔍 Barre de recherche cliquée');
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: AppTheme.primaryColor),
            const SizedBox(width: 12),
            Text(
              hintText,
              style: TextStyle(
                color: AppTheme.textDark.withOpacity(0.5),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
