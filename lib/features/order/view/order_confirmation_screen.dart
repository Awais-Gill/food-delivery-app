import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:food_delivery_app/data/models/cart_item.dart';
import 'package:food_delivery_app/data/models/order.dart';
import 'package:food_delivery_app/data/models/restaurant.dart';
import 'package:food_delivery_app/features/order/cubit/orders_cubit.dart';

class OrderConfirmationScreen extends StatelessWidget {
  final Order order;

  const OrderConfirmationScreen({
    super.key,
    required this.order,
  });

  String _statusTitle(OrderStatus status) {
    switch (status) {
      case OrderStatus.orderAccepted:
        return 'Order Accepted';
      case OrderStatus.preparing:
        return 'Preparing Your Food';
      case OrderStatus.outForDelivery:
        return 'Out for Delivery';
      case OrderStatus.delivered:
        return 'Delivered';
    }
  }

  String _statusSubtitle(OrderStatus status) {
    switch (status) {
      case OrderStatus.orderAccepted:
        return 'Restaurant(s) received your order and are confirming prep.';
      case OrderStatus.preparing:
        return 'Chefs are freshly preparing your items.';
      case OrderStatus.outForDelivery:
        return 'Rider is on the way to your location.';
      case OrderStatus.delivered:
        return 'Enjoy your meal! Your order has arrived.';
    }
  }

  IconData _statusIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.orderAccepted:
        return Icons.receipt_long_rounded;
      case OrderStatus.preparing:
        return Icons.soup_kitchen_rounded;
      case OrderStatus.outForDelivery:
        return Icons.delivery_dining_rounded;
      case OrderStatus.delivered:
        return Icons.check_circle_rounded;
    }
  }

  Widget _summaryRow(String label, String value, {TextStyle? style}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(label, style: style)),
        Text(value, style: style),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, ordersState) {
        // Always read the latest copy of this order from the cubit.
        final current = ordersState.orders.firstWhere(
          (o) => o.id == order.id,
          orElse: () => order,
        );
        final status = current.status;
        final isDelivered = status == OrderStatus.delivered;

        // Group items by restaurant (only restaurants that have items).
        final groups = <String, List<CartItem>>{};
        for (final item in current.items) {
          groups.putIfAbsent(item.food.restaurantId, () => []).add(item);
        }
        Restaurant? restaurantFor(String id) {
          for (final r in current.restaurants) {
            if (r.id == id) return r;
          }
          return null;
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Order Confirmation & Tracking'),
            automaticallyImplyLeading: false,
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Main status card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(
                        _statusIcon(status),
                        size: 56,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _statusTitle(status),
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Order #${current.id}',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _statusSubtitle(status),
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (!isDelivered) ...[
                        const SizedBox(height: 16),
                        LinearProgressIndicator(
                          value: (status.index + 1) / OrderStatus.values.length,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Step ${status.index + 1} of ${OrderStatus.values.length}',
                          style: textTheme.labelMedium?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Timeline
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order Progress',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ...OrderStatus.values.map((step) {
                        final isDone =
                            step.index < status.index || isDelivered;
                        final isCurrent =
                            step.index == status.index && !isDelivered;
                        final indicatorColor = isDone || isCurrent
                            ? colorScheme.primary
                            : colorScheme.outline;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              Icon(
                                isDone
                                    ? Icons.check_circle
                                    : isCurrent
                                        ? Icons.radio_button_checked
                                        : Icons.radio_button_unchecked,
                                color: indicatorColor,
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _statusTitle(step),
                                  style: textTheme.bodyLarge?.copyWith(
                                    fontWeight: (isDone || isCurrent)
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                    color: (isDone || isCurrent)
                                        ? colorScheme.onSurface
                                        : colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              if (isCurrent)
                                Text(
                                  'In Progress',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              else if (isDone)
                                Text(
                                  'Done',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // One card per restaurant that has items in this order
              ...groups.entries.map((entry) {
                final restaurant = restaurantFor(entry.key);
                final items = entry.value;
                final restaurantSubtotal =
                    items.fold<double>(0.0, (sum, i) => sum + i.totalPrice);
                final fee = current.promoCode == 'FREEDEL'
                    ? 0.0
                    : (restaurant?.deliveryFee ?? 0.0);

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.storefront),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    restaurant?.name ?? 'Restaurant',
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (restaurant != null)
                                    Text(
                                      'Estimated delivery: ${restaurant.deliveryTime}',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        ...items.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _summaryRow(
                              '${item.quantity}x ${item.food.name}'
                              '${item.selectedSize != null ? ' (${item.selectedSize!.name})' : ''}',
                              '€${item.totalPrice.toStringAsFixed(2)}',
                            ),
                          ),
                        ),
                        const Divider(height: 20),
                        _summaryRow(
                          'Subtotal',
                          '€${restaurantSubtotal.toStringAsFixed(2)}',
                        ),
                        const SizedBox(height: 6),
                        _summaryRow(
                          'Delivery',
                          fee == 0 ? 'Free' : '€${fee.toStringAsFixed(2)}',
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 4),

              // Grand totals
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order Summary',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _summaryRow(
                        'Subtotal',
                        '€${current.subtotal.toStringAsFixed(2)}',
                      ),
                      const SizedBox(height: 6),
                      _summaryRow(
                        'Delivery Fee',
                        current.deliveryFee == 0
                            ? 'Free'
                            : '€${current.deliveryFee.toStringAsFixed(2)}',
                      ),
                      if (current.discount > 0) ...[
                        const SizedBox(height: 6),
                        _summaryRow(
                          'Discount (${current.promoCode ?? ''})',
                          '-€${current.discount.toStringAsFixed(2)}',
                        ),
                      ],
                      const Divider(height: 20),
                      _summaryRow(
                        'Total Paid',
                        '€${current.total.toStringAsFixed(2)}',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: FilledButton(
                onPressed: () => context.go('/home'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text('Back to Home'),
              ),
            ),
          ),
        );
      },
    );
  }
}