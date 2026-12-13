import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:food_delivery_app/app/global_cubits.dart';
import 'package:food_delivery_app/core/app_strings.dart';
import 'package:food_delivery_app/features/navigation/view/app_drawer.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _userName = 'Guest User';
  String _userEmail = 'guest@example.com';
  String _defaultAddress = 'Mainzer Str. 12, 56068 Koblenz';

  Future<void> _showEditProfileDialog() async {
    final strings = AppStrings.of(context);
    final nameCtrl = TextEditingController(text: _userName);
    final addressCtrl = TextEditingController(text: _defaultAddress);

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.editProfile),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(labelText: strings.nameLabel),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: addressCtrl,
              decoration: InputDecoration(labelText: strings.deliveryAddress),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(strings.clear),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(strings.apply),
          ),
        ],
      ),
    );

    if (saved == true && mounted) {
      setState(() {
        if (nameCtrl.text.trim().isNotEmpty) {
          _userName = nameCtrl.text.trim();
        }
        if (addressCtrl.text.trim().isNotEmpty) {
          _defaultAddress = addressCtrl.text.trim();
        }
      });
    }

    nameCtrl.dispose();
    addressCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.profileTitle),
        actions: [
          IconButton(
            onPressed: _showEditProfileDialog,
            icon: const Icon(Icons.edit_outlined),
            tooltip: strings.editProfile,
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: colorScheme.primaryContainer,
                    child: Icon(
                      Icons.person,
                      size: 32,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _userName,
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _userEmail,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: Text(strings.deliveryAddress),
              subtitle: Text(_defaultAddress),
              trailing: const Icon(Icons.chevron_right),
              onTap: _showEditProfileDialog,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: Text(strings.ordersHistory),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/orders'),
                ),
                const Divider(height: 1),
                // ListTile(
                //   leading: const Icon(Icons.favorite_border),
                //   title: Text(strings.favorites),
                //   trailing: const Icon(Icons.chevron_right),
                //   onTap: () => context.push('/favorites'),
                // ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.shopping_bag_outlined),
                  title: Text(strings.isGerman ? 'Warenkorb' : 'Cart'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/cart'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () {
              context.read<AuthCubit>().logout();
            },
            icon: const Icon(Icons.logout),
            label: Text(strings.logout),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}
