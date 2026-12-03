import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:food_delivery_app/features/cart/bloc/cart_bloc.dart';
import 'package:food_delivery_app/features/cart/bloc/cart_event.dart';
import 'package:food_delivery_app/features/cart/bloc/cart_state.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final TextEditingController _promoController = TextEditingController();

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        if (state.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Your Cart')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 64,
                      color: colorScheme.outline,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Your cart is empty',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Explore restaurants and add your favorite dishes.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () => context.go('/home'),
                      child: const Text('Browse Restaurants'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final restaurantList = state.restaurants.values.toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Your Cart'),
            actions: [
              TextButton(
                onPressed: () =>
                    context.read<CartBloc>().add(const ClearCart()),
                child: const Text('Clear'),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ...restaurantList.map(
                (restaurant) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.storefront),
                    title: Text(
                      restaurant.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Delivery in ${restaurant.deliveryTime} • '
                      '${restaurant.deliveryFee == 0 ? 'Free' : '€${restaurant.deliveryFee.toStringAsFixed(2)}'}',
                    ),
                    trailing: TextButton(
                      onPressed: () =>
                          context.push('/restaurant/${restaurant.id}'),
                      child: const Text('Add more'),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ...state.items.map((item) {
                final details = <String>[
                  if (item.selectedSize != null) item.selectedSize!.name,
                  ...item.selectedAddons.map((a) => '+ ${a.name}'),
                ].join(' • ');

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.food.name,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (details.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  details,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 6),
                              Text(
                                '€${item.totalPrice.toStringAsFixed(2)}',
                                style: textTheme.titleSmall?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => context.read<CartBloc>().add(
                                    UpdateCartItemQuantity(
                                      uniqueKey: item.uniqueKey,
                                      quantity: item.quantity - 1,
                                    ),
                                  ),
                              icon: Icon(
                                item.quantity == 1
                                    ? Icons.delete_outline
                                    : Icons.remove_circle_outline,
                              ),
                            ),
                            Text(
                              '${item.quantity}',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              onPressed: () => context.read<CartBloc>().add(
                                    UpdateCartItemQuantity(
                                      uniqueKey: item.uniqueKey,
                                      quantity: item.quantity + 1,
                                    ),
                                  ),
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _promoController,
                      decoration: InputDecoration(
                        labelText: 'Promo code',
                        hintText: 'WELCOME30, FREEDEL',
                        errorText: state.promoError,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton.tonal(
                    onPressed: () => context.read<CartBloc>().add(
                          ApplyPromoCode(_promoController.text),
                        ),
                    child: const Text('Apply'),
                  ),
                ],
              ),
              if (state.promoCode != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Applied: ${state.promoCode}',
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const Divider(height: 28),
              _PriceRow(
                label: 'Subtotal',
                value: '€${state.subtotal.toStringAsFixed(2)}',
              ),
              const SizedBox(height: 6),
              _PriceRow(
                label: 'Delivery Fee',
                value: state.deliveryFee == 0
                    ? 'Free'
                    : '€${state.deliveryFee.toStringAsFixed(2)}',
              ),
              if (state.discount > 0) ...[
                const SizedBox(height: 6),
                _PriceRow(
                  label: 'Discount (${state.promoCode})',
                  value: '-€${state.discount.toStringAsFixed(2)}',
                ),
              ],
              const Divider(height: 24),
              _PriceRow(
                label: 'Total',
                value: '€${state.total.toStringAsFixed(2)}',
                isBold: true,
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: FilledButton(
                onPressed: () => context.push('/checkout'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: Text(
                  'Proceed to Checkout • €${state.total.toStringAsFixed(2)}',
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;

  const _PriceRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = isBold
        ? Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.bold)
        : Theme.of(context).textTheme.bodyMedium;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}