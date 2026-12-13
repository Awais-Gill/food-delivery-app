import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:food_delivery_app/core/app_strings.dart';
import 'package:food_delivery_app/features/cart/bloc/cart_bloc.dart';
import 'package:food_delivery_app/features/cart/bloc/cart_state.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  void _navigateTo(BuildContext context, String route, {bool replace = false}) {
    Navigator.of(context).pop();
    if (replace) {
      context.go(route);
    } else {
      context.push(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: colorScheme.primaryContainer,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: colorScheme.primary,
                    child: Icon(
                      Icons.person,
                      size: 30,
                      color: colorScheme.onPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    strings.appTitle,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    strings.isGerman
                        ? 'Schnelle Lieferung in deiner Nähe'
                        : 'Fast delivery right to your door',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  ListTile(
                    leading: const Icon(Icons.home_outlined),
                    title: Text(strings.homeTitle),
                    onTap: () => _navigateTo(context, '/home', replace: true),
                  ),
                  ListTile(
                    leading: const Icon(Icons.search),
                    title: Text(strings.search),
                    onTap: () => _navigateTo(context, '/search'),
                  ),
                  BlocBuilder<CartBloc, CartState>(
                    builder: (context, cartState) {
                      return ListTile(
                        leading: const Icon(Icons.shopping_bag_outlined),
                        title: Text(
                          strings.isGerman ? 'Warenkorb' : 'Cart',
                        ),
                        trailing: cartState.isEmpty
                            ? null
                            : Badge(
                                label: Text('${cartState.totalItemCount}'),
                              ),
                        onTap: () => _navigateTo(context, '/cart'),
                      );
                    },
                  ),
                  // ListTile(
                  //   leading: const Icon(Icons.favorite_border),
                  //   title: Text(strings.favorites),
                  //   onTap: () => _navigateTo(context, '/favorites'),
                  // ),
                  ListTile(
                    leading: const Icon(Icons.receipt_long_outlined),
                    title: Text(strings.ordersHistory),
                    onTap: () => _navigateTo(context, '/orders'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: Text(strings.profileTitle),
                    onTap: () => _navigateTo(context, '/profile'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                '${strings.language}: ${strings.isGerman ? 'Deutsch (DE)' : 'English (EN)'}',
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}