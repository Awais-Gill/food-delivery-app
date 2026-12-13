import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:food_delivery_app/data/models/order.dart';

class OrderConfirmationScreen extends StatefulWidget {
  final Order order;

  const OrderConfirmationScreen({
    super.key,
    required this.order,
  });

  @override
  State<OrderConfirmationScreen> createState() => _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState extends State<OrderConfirmationScreen> {
  // Seconds before the simulated order status moves to the next step.
  static const int _secondsPerStep = 60;
  // todo: estimated time count down

  late OrderStatus _currentStatus;
  Timer? _timer;
  int _secondsInCurrentStep = 0;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.order.status;
    _startProgressTimer();
  }

  void _startProgressTimer() {
    _timer?.cancel();
    if (_currentStatus == OrderStatus.delivered) return;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        _secondsInCurrentStep++;
        if (_secondsInCurrentStep >= _secondsPerStep) {
          _secondsInCurrentStep = 0;
          _advanceStatus();
        }
      });
    });
  }

  void _advanceStatus() {
    final nextIndex = _currentStatus.index + 1;
    if (nextIndex < OrderStatus.values.length) {
      _currentStatus = OrderStatus.values[nextIndex];
      if (_currentStatus == OrderStatus.delivered) {
        _timer?.cancel();
      }
    } else {
      _timer?.cancel();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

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
    final remainingSeconds =
        (_secondsPerStep - _secondsInCurrentStep).clamp(0, _secondsPerStep);
    final stepProgress = _currentStatus == OrderStatus.delivered
        ? 1.0
        : (_secondsInCurrentStep / _secondsPerStep).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Confirmation & Tracking'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Main Status & Timer Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(
                    _statusIcon(_currentStatus),
                    size: 56,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _statusTitle(_currentStatus),
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Order #${widget.order.id}',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _statusSubtitle(_currentStatus),
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (_currentStatus != OrderStatus.delivered) ...[
                    const SizedBox(height: 16),
                    LinearProgressIndicator(value: stepProgress),
                    const SizedBox(height: 8),
                    Text(
                      'Next update in ${remainingSeconds}s',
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

          // Step-by-Step Timeline Card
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
                    final isDone = step.index < _currentStatus.index ||
                        _currentStatus == OrderStatus.delivered;
                    final isCurrent = step.index == _currentStatus.index &&
                        _currentStatus != OrderStatus.delivered;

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

          // One card per restaurant: ETA, its items, its subtotal and fee.
          ...widget.order.restaurants.map((restaurant) {
            final items = widget.order.items
                .where((i) => i.food.restaurantId == restaurant.id)
                .toList();
            final restaurantSubtotal =
                items.fold<double>(0.0, (sum, i) => sum + i.totalPrice);
            final fee = widget.order.promoCode == 'FREEDEL'
                ? 0.0
                : restaurant.deliveryFee;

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
                                restaurant.name,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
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

          // Order Summary (grand totals)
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
                    '€${widget.order.subtotal.toStringAsFixed(2)}',
                  ),
                  const SizedBox(height: 6),
                  _summaryRow(
                    'Delivery Fee',
                    widget.order.deliveryFee == 0
                        ? 'Free'
                        : '€${widget.order.deliveryFee.toStringAsFixed(2)}',
                  ),
                  if (widget.order.discount > 0) ...[
                    const SizedBox(height: 6),
                    _summaryRow(
                      'Discount (${widget.order.promoCode ?? ''})',
                      '-€${widget.order.discount.toStringAsFixed(2)}',
                    ),
                  ],
                  const Divider(height: 20),
                  _summaryRow(
                    'Total Paid',
                    '€${widget.order.total.toStringAsFixed(2)}',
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
  }
}