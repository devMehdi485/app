import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/theme.dart';
import '../widgets/custom_button.dart';

/// Écran d'onboarding (introduction)
/// 3 slides expliquant les fonctionnalités de l'app
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingPage> _pages = [
    OnboardingPage(
      icon: Icons.search,
      title: 'Comparez les prix',
      description:
          'Trouvez les meilleurs prix pour vos produits préférés dans tous les magasins de Ouagadougou',
      color: AppTheme.primaryColor,
    ),
    OnboardingPage(
      icon: Icons.location_on,
      title: 'Localisez les fournisseurs',
      description:
          'Découvrez les fournisseurs près de chez vous et calculez la distance en temps réel',
      color: AppTheme.accentColor,
    ),
    OnboardingPage(
      icon: Icons.savings,
      title: 'Économisez de l\'argent',
      description:
          'Réalisez des économies importantes en choisissant les meilleurs prix du marché',
      color: Colors.green.shade600,
    ),
  ];

  @override
  void initState() {
    super.initState();
    print('📖 OnboardingScreen initialisé');
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });
    print('📄 Page changée: $_currentPage');
  }

  Future<void> _completeOnboarding() async {
    print('✅ Onboarding terminé');

    try {
      // Marquer l'onboarding comme vu
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('hasSeenOnboarding', true);

      if (!mounted) return;

      // Naviguer vers la sélection de rôle
      Navigator.of(context).pushReplacementNamed('/role-selection');
    } catch (e) {
      print('❌ Erreur sauvegarde onboarding: $e');
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/role-selection');
    }
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _skipOnboarding() {
    print('⏭️ Onboarding ignoré');
    _completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            // Bouton Skip
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextButton(
                  onPressed: _skipOnboarding,
                  child: Text(
                    'Passer',
                    style: TextStyle(
                      color: AppTheme.textDark.withOpacity(0.6),
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),

            // Pages swipables
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  return _buildPage(_pages[index]);
                },
              ),
            ),

            // Indicateurs de page
            _buildPageIndicators(),
            const SizedBox(height: 24),

            // Bouton Suivant/Commencer
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: CustomButton(
                text:
                    _currentPage == _pages.length - 1 ? 'Commencer' : 'Suivant',
                onPressed: () async => _nextPage(),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(OnboardingPage page) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icône
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              color: page.color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(page.icon, size: 80, color: page.color),
          ),
          const SizedBox(height: 48),

          // Titre
          Text(
            page.title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),

          // Description
          Text(
            page.description,
            style: TextStyle(
              fontSize: 16,
              color: AppTheme.textDark.withOpacity(0.7),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPageIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        _pages.length,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: _currentPage == index ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: _currentPage == index
                ? AppTheme.primaryColor
                : AppTheme.primaryColor.withOpacity(0.3),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}

/// Modèle pour une page d'onboarding
class OnboardingPage {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  OnboardingPage({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });
}
