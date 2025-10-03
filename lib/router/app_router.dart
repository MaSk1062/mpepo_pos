import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/products/product_catalog_screen.dart';
import '../screens/products/product_detail_screen.dart';
import '../screens/orders/order_screen.dart';
import '../screens/orders/cart_screen.dart';
import '../screens/orders/order_detail_screen.dart';
import '../screens/reports/reports_screen.dart';
import '../screens/reports/daily_report_screen.dart';
import '../screens/reports/weekly_report_screen.dart';
import '../screens/einvoice/einvoice_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/splash_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final isAuthenticated = authProvider.isAuthenticated;
      final isAuthPath = state.uri.path.startsWith('/login');

      if (!isAuthenticated && !isAuthPath && state.uri.path != '/splash') {
        return '/login';
      }
      if (isAuthenticated && isAuthPath) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'products',
            builder: (context, state) => const ProductCatalogScreen(),
            routes: [
              GoRoute(
                path: 'detail/:productId',
                builder: (context, state) {
                  final productId = int.parse(state.pathParameters['productId']!);
                  return ProductDetailScreen(productId: productId);
                },
              ),
            ],
          ),
          GoRoute(
            path: 'orders',
            builder: (context, state) => const OrderScreen(),
            routes: [
              GoRoute(
                path: 'detail/:orderId',
                builder: (context, state) {
                  final orderId = int.parse(state.pathParameters['orderId']!);
                  return OrderDetailScreen(orderId: orderId);
                },
              ),
            ],
          ),
          GoRoute(
            path: 'cart',
            builder: (context, state) => const CartScreen(),
          ),
          GoRoute(
            path: 'reports',
            builder: (context, state) => const ReportsScreen(),
            routes: [
              GoRoute(
                path: 'daily',
                builder: (context, state) => const DailyReportScreen(),
              ),
              GoRoute(
                path: 'weekly',
                builder: (context, state) => const WeeklyReportScreen(),
              ),
            ],
          ),
          GoRoute(
            path: 'einvoice',
            builder: (context, state) => const EInvoiceScreen(),
          ),
          GoRoute(
            path: 'profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'The page you are looking for does not exist.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/home'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
}
