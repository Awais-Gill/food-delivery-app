import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:food_delivery_app/data/models/order.dart';
import 'package:food_delivery_app/data/repositories/catalog_repository.dart';
import 'package:food_delivery_app/features/admin/admin/view/admin_dashboard_screen.dart';
import 'package:food_delivery_app/features/admin/admin/view/admin_menu_screen.dart';
import 'package:food_delivery_app/features/admin/admin/view/admin_orders_screen.dart';
import 'package:food_delivery_app/features/auth/view/login_screen.dart';
import 'package:food_delivery_app/features/auth/view/signup_screen.dart';
import 'package:food_delivery_app/features/cart/view/cart_screen.dart';
import 'package:food_delivery_app/features/catalog/bloc/food_detail_bloc.dart';
import 'package:food_delivery_app/features/catalog/bloc/restaurant_detail_bloc.dart';
import 'package:food_delivery_app/features/catalog/bloc/restaurant_detail_event.dart';
import 'package:food_delivery_app/features/catalog/view/food_detail_screen.dart';
import 'package:food_delivery_app/features/catalog/view/restaurant_detail_screen.dart';
import 'package:food_delivery_app/features/home/bloc/home_bloc.dart';
import 'package:food_delivery_app/features/home/bloc/home_event.dart';
import 'package:food_delivery_app/features/home/view/home_screen.dart';
import 'package:food_delivery_app/features/onboarding/view/onboarding_screen.dart';
import 'package:food_delivery_app/features/order/view/checkout_screen.dart';
import 'package:food_delivery_app/features/order/view/order_confirmation_screen.dart';
import 'package:food_delivery_app/features/order/view/orders_history_screen.dart';
import 'package:food_delivery_app/features/profile/view/profile_screen.dart';
import 'package:food_delivery_app/features/search/view/search_screen.dart';
import 'package:food_delivery_app/features/splash/view/splash_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'global_cubits.dart';

/// Bridges Bloc/Cubit streams into a ChangeNotifier for GoRouter.refreshListenable
class GoRouterRefreshStream extends ChangeNotifier {
  late final List<StreamSubscription<dynamic>> _subscriptions;

  GoRouterRefreshStream(List<Stream<dynamic>> streams) {
    notifyListeners();
    _subscriptions = streams
        .map(
          (stream) =>
              stream.asBroadcastStream().listen((_) => notifyListeners()),
        )
        .toList();
  }

  @override
  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    super.dispose();
  }
}

class AppRouter {
  final OnboardingCubit onboardingCubit;
  final AuthCubit authCubit;

  AppRouter({required this.onboardingCubit, required this.authCubit});

  late final GoRouter router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream([
      onboardingCubit.stream,
      authCubit.stream,
    ]),
    redirect: (context, state) {
      final loc = state.matchedLocation;
      if (loc == '/splash') {
        return null; // Splash handles initial timed transition
      }

      final onboarded = onboardingCubit.state.completed;
      final authState = authCubit.state;
      final loggedIn = authState.isLoggedIn;
      final isAuthRoute =
          loc == '/onboarding' || loc == '/login' || loc == '/signup';
      final isAdminRoute = loc == '/admin' || loc.startsWith('/admin/');

      if (!onboarded && loc != '/onboarding') {
        return '/onboarding';
      }
      if (onboarded && !loggedIn && loc != '/login' && loc != '/signup') {
        return '/login';
      }
      if (onboarded && loggedIn) {
        if (authState.isAdmin) {
          if (isAuthRoute || !isAdminRoute) {
            return '/admin';
          }
          return null;
        } else {
          if (isAuthRoute || isAdminRoute) {
            return '/home';
          }
          return null;
        }
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),

      // Customer Routes
      GoRoute(
        path: '/home',
        builder: (context, state) => BlocProvider(
          create: (_) =>
              HomeBloc(repository: const CatalogRepository())
                ..add(const LoadHome()),
          child: const HomeScreen(),
        ),
      ),
      GoRoute(
        path: '/search',
        builder: (context, state) =>
            const SearchScreen(),
      ),
      GoRoute(
        path: '/restaurant/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return BlocProvider(
            create: (_) =>
                RestaurantDetailBloc(repository: const CatalogRepository())
                  ..add(LoadRestaurantMenu(restaurantId: id)),
            child: RestaurantDetailScreen(),
          );
        },
      ),
      GoRoute(
        path: '/food/:id',
        builder: (context, state) {
          final foodId = state.pathParameters['id']!;
          return BlocProvider(
            create: (context) =>
                FoodDetailBloc(repository: const CatalogRepository())
                  ..add(LoadFoodDetail(foodId)),
            child: const FoodDetailScreen(),
          );
        },
      ),
      GoRoute(path: '/cart', builder: (context, state) => const CartScreen()),
      GoRoute(
        path: '/order-confirmation',
        builder: (context, state) {
          final order = state.extra is Order ? state.extra as Order : null;
          if (order == null) {
            return const _MissingOrderScreen();
          }
          return OrderConfirmationScreen(order: order);
        },
      ),
      GoRoute(
        path: '/checkout',
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/favorites',
        builder: (context, state) => const _PlaceholderScreen('Favorites'),
      ),
      GoRoute(
        path: '/orders',
        builder: (context, state) {
          final orders = state.extra is List<Order>
              ? state.extra as List<Order>
              : null;
          return OrdersHistoryScreen(orders: orders);
        },
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),

      // Admin Routes
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: '/admin/orders',
        builder: (context, state) => const AdminOrdersScreen(),
      ),
      GoRoute(
        path: '/admin/menu',
        builder: (context, state) => const AdminMenuScreen(),
      ),
    ],
  );
}

class _MissingOrderScreen extends StatelessWidget {
  const _MissingOrderScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order Confirmation')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('No active order summary found.'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go('/home'),
                child: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlaceholderScreen extends StatelessWidget {
  final String title;
  const _PlaceholderScreen(this.title);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text(title)),
    );
  }
}
