import 'package:food_delivery_app/app/locale_cubit.dart';
import 'package:food_delivery_app/core/app_strings.dart';
import 'package:food_delivery_app/features/admin/widgets/admin_drawer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.adminDashboard),
        actions: [
          TextButton.icon(
            onPressed: () => context.read<LocaleCubit>().toggleLanguage(),
            icon: const Icon(Icons.language, size: 18),
            label: Text(strings.isGerman ? 'DE' : 'EN'),
          ),
        ],
      ),
      drawer: const AdminDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  label: strings.totalOrders,
                  value: '18',
                  icon: Icons.receipt_long_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricCard(
                  label: strings.totalRevenue,
                  value: '€412.50',
                  icon: Icons.euro_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                backgroundColor: colorScheme.primaryContainer,
                child: Icon(
                  Icons.soup_kitchen_rounded,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              title: Text(
                strings.manageOrders,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                strings.isGerman
                    ? 'Aktive Bestellungen annehmen, zubereiten und ausliefern'
                    : 'Accept, prepare, and dispatch incoming orders',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go('/admin/orders'),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                backgroundColor: colorScheme.secondaryContainer,
                child: Icon(
                  Icons.restaurant_menu_rounded,
                  color: colorScheme.onSecondaryContainer,
                ),
              ),
              title: Text(
                strings.manageMenu,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                strings.isGerman
                    ? 'Gerichte und Verfügbarkeit verwalten'
                    : 'Manage dishes and availability',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go('/admin/menu'),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: colorScheme.primary),
            const SizedBox(height: 10),
            Text(
              value,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}