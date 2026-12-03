import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:food_delivery_app/core/app_strings.dart';
import 'package:food_delivery_app/data/models/order.dart';
import 'package:food_delivery_app/features/admin/widgets/admin_drawer.dart';
import 'package:food_delivery_app/features/order/cubit/orders_cubit.dart';
import 'package:material_ui/material_ui.dart';

class AdminOrdersScreen extends StatelessWidget {
  const AdminOrdersScreen({super.key});

  OrderStatus? _nextStatus(OrderStatus current) {
    switch (current) {
      case OrderStatus.orderAccepted:
        return OrderStatus.preparing;
      case OrderStatus.preparing:
        return OrderStatus.outForDelivery;
      case OrderStatus.outForDelivery:
        return OrderStatus.delivered;
      case OrderStatus.delivered:
        return null;
    }
  }

  String _statusLabel(OrderStatus status, AppStrings strings) {
    switch (status) {
      case OrderStatus.orderAccepted:
        return strings.isGerman ? 'Angenommen' : 'Order Accepted';
      case OrderStatus.preparing:
        return strings.isGerman ? 'In Zubereitung' : 'Preparing';
      case OrderStatus.outForDelivery:
        return strings.isGerman ? 'Unterwegs' : 'Out for Delivery';
      case OrderStatus.delivered:
        return strings.isGerman ? 'Geliefert' : 'Delivered';
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(strings.manageOrders)),
      drawer: const AdminDrawer(),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          final orders = state.orders;

          if (orders.isEmpty) {
            return Center(child: Text(strings.noOrdersFound));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              final next = _nextStatus(order.status);

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Order #${order.id}',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Chip(
                            label: Text(_statusLabel(order.status, strings)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('${order.customerName} • ${order.phoneNumber}'),
                      const SizedBox(height: 2),
                      Text(
                        order.deliveryAddress,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '€${order.total.toStringAsFixed(2)}',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.primary,
                            ),
                          ),
                          if (next != null)
                            FilledButton.tonal(
                              onPressed: () => context
                                  .read<OrdersCubit>()
                                  .advanceOrderStatus(order.id),
                              child: Text(
                                '${strings.nextStatus}: ${_statusLabel(next, strings)}',
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}