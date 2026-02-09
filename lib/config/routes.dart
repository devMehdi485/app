import 'package:flutter/material.dart';
import '../screens/splash_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/auth/role_selection_screen.dart';
import '../screens/auth/auth_entry_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/consumer/home_screen.dart';
import '../screens/consumer/search_screen.dart';
import '../screens/consumer/product_detail_screen.dart';
import '../screens/consumer/map_screen_openstreetmap.dart';
import '../screens/consumer/cart_screen.dart';
import '../screens/consumer/profile_screen.dart';
import '../screens/supplier/dashboard_screen.dart';
import '../screens/supplier/products_list_screen.dart';
import '../screens/supplier/add_product_screen.dart';
import '../screens/supplier/edit_product_screen.dart';
import '../screens/supplier/supplier_profile_screen.dart';
import '../screens/supplier/notifications_screen.dart';
import '../screens/consumer/category_products_screen.dart';

class AppRoutes {
  // Noms des routes
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String roleSelection = '/role-selection';
  static const String authEntry = '/auth-entry';
  static const String login = '/login';
  static const String signup = '/signup';

  // Routes consommateur
  static const String consumerHome = '/consumer/home';
  static const String search = '/consumer/search';
  static const String productDetail = '/consumer/product-detail';
  static const String map = '/consumer/map';
  static const String cart = '/consumer/cart';
  static const String consumerProfile = '/consumer/profile';

  // Routes fournisseur
  static const String supplierDashboard = '/supplier/dashboard';
  static const String productsList = '/supplier/products';
  static const String addProduct = '/supplier/add-product';
  static const String editProduct = '/supplier/edit-product';
  static const String supplierProfile = '/supplier/profile';
  static const String notifications = '/supplier/notifications';

  // Map des routes
  static Map<String, WidgetBuilder> routes = {
    splash: (context) => const SplashScreen(),
    onboarding: (context) => const OnboardingScreen(),
    roleSelection: (context) => const RoleSelectionScreen(),
    // login et signup nécessitent le role en arguments, donc pas dans routes statiques

    // Consommateur
    consumerHome: (context) => const ConsumerHomeScreen(),
    search: (context) => const SearchScreen(),
    // productDetail nécessite des arguments, donc pas dans routes statiques
    map: (context) => const MapScreen(),
    cart: (context) => const CartScreen(),
    consumerProfile: (context) => const ConsumerProfileScreen(),

    // Fournisseur
    supplierDashboard: (context) => const SupplierDashboardScreen(),
    productsList: (context) => const ProductsListScreen(),
    addProduct: (context) => const AddProductScreen(),
    // editProduct nécessite des arguments, donc pas dans routes statiques
    supplierProfile: (context) => const SupplierProfileScreen(),
    notifications: (context) => const NotificationsScreen(),

    // Aliases pour compatibilité
    '/supplier-dashboard': (context) => const SupplierDashboardScreen(),
    '/supplier-products': (context) => const ProductsListScreen(),
    '/supplier-add-product': (context) => const AddProductScreen(),
    '/supplier-profile': (context) => const SupplierProfileScreen(),
    '/consumer/category-products': (context) => const CategoryProductsScreen(),
  };

  // Route generator pour gérer les routes avec arguments
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    print('🔍 Navigation vers: ${settings.name}');

    // Routes avec arguments
    if (settings.name == authEntry) {
      final args = settings.arguments as Map<String, dynamic>?;
      if (args != null && args.containsKey('role')) {
        return MaterialPageRoute(
          builder: (context) => AuthEntryScreen(
            role: args['role'] as String,
          ),
        );
      }
      // Si pas d'arguments, role par défaut
      return MaterialPageRoute(
          builder: (context) => const AuthEntryScreen(role: 'consumer'));
    }

    if (settings.name == login) {
      final args = settings.arguments as Map<String, dynamic>?;
      final role = args?['role'] as String?;
      return MaterialPageRoute(
        builder: (context) => LoginScreen(role: role),
      );
    }

    if (settings.name == signup) {
      final args = settings.arguments as Map<String, dynamic>?;
      final role = args?['role'] as String? ?? 'consumer';
      return MaterialPageRoute(
        builder: (context) => SignupScreen(role: role),
      );
    }

    if (settings.name == productDetail) {
      final args = settings.arguments as Map<String, dynamic>?;
      if (args != null && args.containsKey('productId')) {
        return MaterialPageRoute(
          builder: (context) => ProductDetailScreen(
            productId: args['productId'] as String,
          ),
        );
      }
      // Si pas d'arguments, retour au home
      print('❌ productDetail sans productId, retour au home');
      return MaterialPageRoute(
          builder: (context) => const ConsumerHomeScreen());
    }

    if (settings.name == editProduct) {
      // EditProductScreen utilise ModalRoute.of(context)?.settings.arguments
      // Donc on passe juste l'ID comme argument direct (String)
      final documentId = settings.arguments as String?;
      if (documentId != null) {
        return MaterialPageRoute(
          builder: (context) => const EditProductScreen(),
          settings: RouteSettings(arguments: documentId),
        );
      }
      // Si pas d'arguments, retour au dashboard
      print('❌ editProduct sans documentId, retour au dashboard');
      return MaterialPageRoute(
          builder: (context) => const SupplierDashboardScreen());
    }

    // Routes statiques
    final builder = routes[settings.name];
    if (builder != null) {
      return MaterialPageRoute(builder: builder);
    }

    // Route non trouvée
    print('❌ Route non trouvée: ${settings.name}');
    return MaterialPageRoute(
      builder: (context) => Scaffold(
        body: Center(
          child: Text('Route non trouvée: ${settings.name}'),
        ),
      ),
    );
  }

  // Helper pour naviguer vers product detail
  static Future<void> navigateToProductDetail(
    BuildContext context,
    String productId,
  ) {
    print('🔍 Navigation vers produit: $productId');
    return Navigator.pushNamed(
      context,
      productDetail,
      arguments: {'productId': productId},
    );
  }

  // Helper pour naviguer vers edit product
  static Future<void> navigateToEditProduct(
    BuildContext context,
    String documentId,
  ) {
    print('✏️ Navigation vers édition produit: $documentId');
    return Navigator.pushNamed(
      context,
      editProduct,
      arguments: documentId, // Passer directement le String, pas un Map
    );
  }
}
