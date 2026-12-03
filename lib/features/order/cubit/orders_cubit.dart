import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import '../../../data/models/order.dart';

class OrdersState extends Equatable {
  final List<Order> orders;

  const OrdersState({
    this.orders = const [],
  });

  OrdersState copyWith({
    List<Order>? orders,
  }) {
    return OrdersState(
      orders: orders ?? this.orders,
    );
  }

  Map<String, dynamic> toJson() => {
        'orders': orders.map((o) => o.toJson()).toList(),
      };

  factory OrdersState.fromJson(Map<String, dynamic> json) {
    return OrdersState(
      orders: (json['orders'] as List<dynamic>? ?? [])
          .map((e) => Order.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [orders];
}

class OrdersCubit extends HydratedCubit<OrdersState> {
  OrdersCubit({List<Order>? initialOrders})
      : super(OrdersState(orders: initialOrders ?? _defaultOrders()));

  void placeOrder(Order order) {
    emit(state.copyWith(orders: [order, ...state.orders]));
  }

  void advanceOrderStatus(String orderId) {
    final updated = state.orders.map((order) {
      if (order.id != orderId) return order;
      final next = _nextStatus(order.status);
      return next == null ? order : order.copyWith(status: next);
    }).toList();

    emit(state.copyWith(orders: updated));
  }

  void updateOrderStatus(String orderId, OrderStatus status) {
    final updated = state.orders.map((order) {
      if (order.id == orderId) {
        return order.copyWith(status: status);
      }
      return order;
    }).toList();

    emit(state.copyWith(orders: updated));
  }

  @override
  OrdersState? fromJson(Map<String, dynamic> json) {
    try {
      return OrdersState.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(OrdersState state) => state.toJson();

  static OrderStatus? _nextStatus(OrderStatus current) {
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

  static List<Order> _defaultOrders() {
    final now = DateTime.now();
    return [
      Order(
        id: '849201',
        restaurants: const [],
        items: const [],
        subtotal: 24.50,
        discount: 0,
        deliveryFee: 2.50,
        total: 27.00,
        customerName: 'Max Mustermann',
        phoneNumber: '+49 170 1112233',
        deliveryAddress: 'Mainzer Str. 12, 56068 Koblenz',
        paymentMethod: PaymentMethod.card,
        createdAt: now.subtract(const Duration(minutes: 12)),
        status: OrderStatus.preparing,
      ),
      Order(
        id: '849198',
        restaurants: const [],
        items: const [],
        subtotal: 19.80,
        discount: 0,
        deliveryFee: 1.99,
        total: 21.79,
        customerName: 'Anna Schmidt',
        phoneNumber: '+49 171 4445566',
        deliveryAddress: 'Löhrstraße 45, 56068 Koblenz',
        paymentMethod: PaymentMethod.cashOnDelivery,
        createdAt: now.subtract(const Duration(minutes: 20)),
        status: OrderStatus.orderAccepted,
      ),
      Order(
        id: '849155',
        restaurants: const [],
        items: const [],
        subtotal: 18.00,
        discount: 3.00,
        deliveryFee: 0,
        total: 15.00,
        promoCode: 'WELCOME30',
        customerName: 'Guest User',
        phoneNumber: '+49 170 0000000',
        deliveryAddress: 'Mainzer Str. 12, 56068 Koblenz',
        paymentMethod: PaymentMethod.cashOnDelivery,
        createdAt: now.subtract(const Duration(days: 2, hours: 3)),
        status: OrderStatus.delivered,
      ),
    ];
  }
}