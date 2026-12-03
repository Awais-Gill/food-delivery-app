import 'package:equatable/equatable.dart';
import 'package:food_delivery_app/data/models/cart_item.dart';
import 'package:food_delivery_app/data/models/restaurant.dart';

enum OrderStatus {
  orderAccepted,
  preparing,
  outForDelivery,
  delivered,
}

enum PaymentMethod {
  card,
  cashOnDelivery,
  digitalWallet,
}

class Order extends Equatable {
  final String id;
  final List<Restaurant> restaurants;
  final List<CartItem> items;
  final double subtotal;
  final double discount;
  final double deliveryFee;
  final double total;
  final String? promoCode;
  final String customerName;
  final String phoneNumber;
  final String deliveryAddress;
  final String? deliveryNote;
  final PaymentMethod paymentMethod;
  final DateTime createdAt;
  final OrderStatus status;

  const Order({
    required this.id,
    required this.restaurants,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.deliveryFee,
    required this.total,
    this.promoCode,
    required this.customerName,
    required this.phoneNumber,
    required this.deliveryAddress,
    this.deliveryNote,
    required this.paymentMethod,
    required this.createdAt,
    this.status = OrderStatus.orderAccepted,
  });

  Order copyWith({
    String? id,
    List<Restaurant>? restaurants,
    List<CartItem>? items,
    double? subtotal,
    double? discount,
    double? deliveryFee,
    double? total,
    String? promoCode,
    String? customerName,
    String? phoneNumber,
    String? deliveryAddress,
    String? deliveryNote,
    PaymentMethod? paymentMethod,
    DateTime? createdAt,
    OrderStatus? status,
  }) {
    return Order(
      id: id ?? this.id,
      restaurants: restaurants ?? this.restaurants,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      discount: discount ?? this.discount,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      total: total ?? this.total,
      promoCode: promoCode ?? this.promoCode,
      customerName: customerName ?? this.customerName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      deliveryNote: deliveryNote ?? this.deliveryNote,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'restaurants': restaurants.map((r) => r.toJson()).toList(),
        'items': items.map((i) => i.toJson()).toList(),
        'subtotal': subtotal,
        'discount': discount,
        'deliveryFee': deliveryFee,
        'total': total,
        'promoCode': promoCode,
        'customerName': customerName,
        'phoneNumber': phoneNumber,
        'deliveryAddress': deliveryAddress,
        'deliveryNote': deliveryNote,
        'paymentMethod': paymentMethod.name,
        'createdAt': createdAt.toIso8601String(),
        'status': status.name,
      };

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as String,
      restaurants: (json['restaurants'] as List<dynamic>? ?? [])
          .map((e) => Restaurant.fromJson(e as Map<String, dynamic>))
          .toList(),
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      subtotal: (json['subtotal'] as num).toDouble(),
      discount: (json['discount'] as num).toDouble(),
      deliveryFee: (json['deliveryFee'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      promoCode: json['promoCode'] as String?,
      customerName: json['customerName'] as String,
      phoneNumber: json['phoneNumber'] as String,
      deliveryAddress: json['deliveryAddress'] as String,
      deliveryNote: json['deliveryNote'] as String?,
      paymentMethod: PaymentMethod.values.firstWhere(
        (e) => e.name == json['paymentMethod'],
        orElse: () => PaymentMethod.card,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      status: OrderStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => OrderStatus.orderAccepted,
      ),
    );
  }

  @override
  List<Object?> get props => [
        id,
        restaurants,
        items,
        subtotal,
        discount,
        deliveryFee,
        total,
        promoCode,
        customerName,
        phoneNumber,
        deliveryAddress,
        deliveryNote,
        paymentMethod,
        createdAt,
        status,
      ];
}