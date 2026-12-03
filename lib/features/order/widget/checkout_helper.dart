// lib\features\order\view\checkout_screen.dart

import 'package:food_delivery_app/core/app_strings.dart';
import 'package:food_delivery_app/data/models/order.dart';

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