import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:food_delivery_app/core/app_strings.dart';
import 'package:food_delivery_app/data/models/order.dart';
import 'package:food_delivery_app/data/models/restaurant.dart';
import 'package:food_delivery_app/features/cart/bloc/cart_bloc.dart';
import 'package:food_delivery_app/features/cart/bloc/cart_event.dart';
import 'package:food_delivery_app/features/cart/bloc/cart_state.dart';
import 'package:food_delivery_app/features/order/cubit/orders_cubit.dart';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _streetController = TextEditingController();
  final _cityPostalController = TextEditingController();
  final _noteController = TextEditingController();

  PaymentMethod _selectedPayment = PaymentMethod.card;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _streetController.dispose();
    _cityPostalController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submitOrder(CartState cartState) {
    if (cartState.items.isEmpty) return;
    if (!_formKey.currentState!.validate()) return;

    final fullAddress =
        '${_streetController.text.trim()}, ${_cityPostalController.text.trim()}';

    final order = Order(
      id: DateTime.now().millisecondsSinceEpoch.toString().substring(7),
      restaurants: cartState.itemsByRestaurant.keys
          .map((id) => cartState.restaurants[id])
          .whereType<Restaurant>()
          .toList(),
      items: List.of(cartState.items),
      subtotal: cartState.subtotal,
      discount: cartState.discount,
      deliveryFee: cartState.deliveryFee,
      total: cartState.total,
      promoCode: cartState.promoCode,
      customerName: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      deliveryAddress: fullAddress,
      deliveryNote: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      paymentMethod: _selectedPayment,
      createdAt: DateTime.now(),
    );

    context.read<OrdersCubit>().placeOrder(order);
    context.read<CartBloc>().add(const ClearCart());
    context.go('/order-confirmation', extra: order);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return BlocBuilder<CartBloc, CartState>(
      builder: (context, cartState) {
        if (cartState.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: Text(strings.checkoutTitle)),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    strings.isGerman
                        ? 'Dein Warenkorb ist leer.'
                        : 'Your cart is empty.',
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => context.go('/home'),
                    child: Text(strings.restaurants),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(title: Text(strings.checkoutTitle)),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  strings.deliveryDetails,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: strings.nameLabel,
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? strings.fieldRequired
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: strings.phoneLabel,
                    prefixIcon: const Icon(Icons.phone_outlined),
                  ),
                  validator: (v) => (v == null || v.trim().length < 6)
                      ? (strings.isGerman
                            ? 'Bitte gib eine gültige Telefonnummer ein'
                            : 'Enter a valid phone number')
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _streetController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: strings.streetAddressLabel,
                    prefixIcon: const Icon(Icons.home_outlined),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? strings.fieldRequired
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _cityPostalController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: strings.cityPostalLabel,
                    prefixIcon: const Icon(Icons.location_city_outlined),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? strings.fieldRequired
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _noteController,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: strings.deliveryNoteLabel,
                    prefixIcon: const Icon(Icons.note_outlined),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  strings.paymentMethodLabel,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...PaymentMethod.values.map(
                  (method) => RadioListTile<PaymentMethod>(
                    contentPadding: EdgeInsets.zero,
                    value: method,
                    groupValue: _selectedPayment,
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedPayment = val);
                      }
                    },
                    title: Text(paymentMethodText(method, strings)),
                  ),
                ),
                const Divider(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(strings.isGerman ? 'Zwischensumme' : 'Subtotal'),
                    Text('€${cartState.subtotal.toStringAsFixed(2)}'),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(strings.isGerman ? 'Liefergebühr' : 'Delivery Fee'),
                    Text(
                      cartState.deliveryFee == 0
                          ? (strings.isGerman ? 'Kostenlos' : 'Free')
                          : '€${cartState.deliveryFee.toStringAsFixed(2)}',
                    ),
                  ],
                ),
                if (cartState.discount > 0) ...[
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        strings.isGerman
                            ? 'Rabatt (${cartState.promoCode ?? ''})'
                            : 'Discount (${cartState.promoCode ?? ''})',
                      ),
                      Text('-€${cartState.discount.toStringAsFixed(2)}'),
                    ],
                  ),
                ],
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      strings.isGerman ? 'Gesamtbetrag' : 'Total to Pay',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '€${cartState.total.toStringAsFixed(2)}',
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
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: FilledButton(
                onPressed: () => _submitOrder(cartState),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: Text(
                  '${strings.confirmOrder} • €${cartState.total.toStringAsFixed(2)}',
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

String paymentMethodText(PaymentMethod method, AppStrings strings) {
  switch (method) {
    case PaymentMethod.card:
      return strings.paymentCard;
    case PaymentMethod.cashOnDelivery:
      return strings.paymentCashOnDelivery;
    case PaymentMethod.digitalWallet:
      return strings.paymentDigitalWallet;
  }
}
