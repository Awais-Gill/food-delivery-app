import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:food_delivery_app/core/app_strings.dart';
import 'package:food_delivery_app/data/models/order.dart';
import 'package:food_delivery_app/features/navigation/view/app_drawer.dart';
import 'package:food_delivery_app/features/order/cubit/orders_cubit.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum OrderHistoryFilter {
  all,
  inProgress,
  delivered,
}

class OrdersHistoryScreen extends StatefulWidget {
  final List<Order>? orders;

  const OrdersHistoryScreen({
    super.key,
    this.orders,
  });

  @override
  State<OrdersHistoryScreen> createState() => _OrdersHistoryScreenState();
}

class _OrdersHistoryScreenState extends State<OrdersHistoryScreen> {
  OrderHistoryFilter _selectedFilter = OrderHistoryFilter.all;

  List<Order> _applyFilter(List<Order> sourceOrders) {
    switch (_selectedFilter) {
      case OrderHistoryFilter.all:
        return sourceOrders;
      case OrderHistoryFilter.inProgress:
        return sourceOrders
            .where((order) => order.status != OrderStatus.delivered)
            .toList();
      case OrderHistoryFilter.delivered:
        return sourceOrders
            .where((order) => order.status == OrderStatus.delivered)
            .toList();
    }
  }

  String _filterLabel(OrderHistoryFilter filter, AppStrings strings) {
    switch (filter) {
      case OrderHistoryFilter.all:
        return strings.allOrders;
      case OrderHistoryFilter.inProgress:
        return strings.inProgressOrders;
      case OrderHistoryFilter.delivered:
        return strings.deliveredOrders;
    }
  }

  String _statusText(OrderStatus status, AppStrings strings) {
    switch (status) {
      case OrderStatus.orderAccepted:
        return strings.isGerman ? 'Bestellung angenommen' : 'Order Accepted';
      case OrderStatus.preparing:
        return strings.isGerman ? 'Wird zubereitet' : 'Preparing';
      case OrderStatus.outForDelivery:
        return strings.isGerman ? 'Unterwegs' : 'Out for Delivery';
      case OrderStatus.delivered:
        return strings.deliveredOrders;
    }
  }

  String _formatDate(DateTime dateTime) {
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$day.$month.${dateTime.year} • $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.ordersHistory),
      ),
      drawer: const AppDrawer(),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, ordersState) {
          final sourceOrders = widget.orders ?? ordersState.orders;
          // Copy before sorting so the cubit's own list is never mutated.
          final visibleOrders = List<Order>.of(_applyFilter(sourceOrders))
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

          return Column(
            children: [
              // Filter Chips Bar
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: OrderHistoryFilter.values.map((filter) {
                    final isSelected = _selectedFilter == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        selected: isSelected,
                        label: Text(_filterLabel(filter, strings)),
                        onSelected: (_) {
                          setState(() => _selectedFilter = filter);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              // Orders List
              Expanded(
                child: visibleOrders.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 56,
                                color: colorScheme.outline,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                strings.noOrdersFound,
                                style: textTheme.titleMedium,
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: visibleOrders.length,
                        itemBuilder: (context, index) {
                          final order = visibleOrders[index];
                          final status = order.status;
                          final isDelivered = status == OrderStatus.delivered;
                          final restaurantNames = order.restaurants.isEmpty
                              ? (strings.isGerman
                                    ? 'Ausgewählte Restaurants'
                                    : 'Selected Restaurants')
                              : order.restaurants.map((r) => r.name).join(', ');
                          final itemCount = order.items.fold<int>(
                            0,
                            (sum, item) => sum + item.quantity,
                          );

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => context.push(
                                '/order-confirmation',
                                extra: order,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Order #${order.id}',
                                          style: textTheme.titleMedium?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Chip(
                                          visualDensity: VisualDensity.compact,
                                          backgroundColor: isDelivered
                                              ? colorScheme.secondaryContainer
                                              : colorScheme.primaryContainer,
                                          label: Text(
                                            _statusText(status, strings),
                                            style: textTheme.labelSmall?.copyWith(
                                              fontWeight: FontWeight.w600,
                                              color: isDelivered
                                                  ? colorScheme.onSecondaryContainer
                                                  : colorScheme.onPrimaryContainer,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      restaurantNames,
                                      style: textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _formatDate(order.createdAt),
                                      style: textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const Divider(height: 20),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          itemCount > 0
                                              ? '$itemCount ${strings.isGerman ? 'Artikel' : 'items'}'
                                              : (strings.isGerman
                                                    ? 'Bestellübersicht'
                                                    : 'Order summary'),
                                          style: textTheme.bodyMedium?.copyWith(
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                        Text(
                                          '€${order.total.toStringAsFixed(2)}',
                                          style: textTheme.titleMedium?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: colorScheme.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}