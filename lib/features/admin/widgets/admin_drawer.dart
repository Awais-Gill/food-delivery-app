import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:food_delivery_app/app/global_cubits.dart';
import 'package:food_delivery_app/app/locale_cubit.dart';
import 'package:food_delivery_app/core/app_strings.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AdminDrawer extends StatelessWidget {
  const AdminDrawer({super.key});

  void _go(BuildContext context, String route) {
    Navigator.of(context).pop();
    context.go(route);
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
                      Icons.admin_panel_settings,
                      size: 30,
                      color: colorScheme.onPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    strings.adminDashboard,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    strings.isGerman
                        ? 'Verwaltung & Bestellstatus'
                        : 'Operations & Order Queue',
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
                    leading: const Icon(Icons.dashboard_outlined),
                    title: Text(strings.adminDashboard),
                    onTap: () => _go(context, '/admin'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.receipt_long_outlined),
                    title: Text(strings.manageOrders),
                    onTap: () => _go(context, '/admin/orders'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.restaurant_menu_outlined),
                    title: Text(strings.manageMenu),
                    onTap: () => _go(context, '/admin/menu'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.language),
                    title: Text(
                      '${strings.language}: ${strings.isGerman ? 'DE' : 'EN'}',
                    ),
                    onTap: () {
                      context.read<LocaleCubit>().toggleLanguage();
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    }
                    context.read<AuthCubit>().logout();
                  },
                  icon: const Icon(Icons.logout),
                  label: Text(strings.isGerman ? 'Abmelden' : 'Log Out'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
