
import 'package:netyark/model/product.dart';

class CheckoutData {
  final List<CartItem> cartItems;
  final double totalAmount;
  final List<BillingAddress> billingAddresses;
  final List<DeliveryMethod> deliveryMethods;
  final List<PaymentMethod> paymentMethods;
  final List<Store> stores;

  CheckoutData({
    required this.cartItems,
    required this.totalAmount,
    required this.billingAddresses,
    required this.deliveryMethods,
    required this.paymentMethods,
    required this.stores,
  });

  factory CheckoutData.fromJson(Map<String, dynamic> json) {
    return CheckoutData(
      cartItems: (json['cart_items'] as List)
          .map((item) => CartItem.fromJson(item))
          .toList(),
      totalAmount: (json['total_amount'] as num).toDouble(),
      billingAddresses: (json['billing_addresses'] as List)
          .map((item) => BillingAddress.fromJson(item))
          .toList(),
      deliveryMethods: (json['delivery_methods'] as List)
          .map((item) => DeliveryMethod.fromJson(item))
          .toList(),
      paymentMethods: (json['payment_methods'] as List)
          .map((item) => PaymentMethod.fromJson(item))
          .toList(),
      stores: (json['stores'] as List)
          .map((item) => Store.fromJson(item))
          .toList(),
    );
  }
}

class CartItem {
  final int quantity;
  final Product product;
  final ProductVariant? variant;

  CartItem({
    required this.quantity,
    required this.product,
    this.variant,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      quantity: json['quantity'] ?? 1,
      product: Product.fromJson(json['product'] ?? {}),
      variant: json['variant'] != null
          ? ProductVariant.fromJson(json['variant'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'quantity': quantity,
      'product_id': product.id,
      if (variant != null) 'variant_id': variant!.id,
    };
  }
}

class BillingAddress {
  final int id;
  final String fullName;
  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String country;
  final String phone;

  BillingAddress({
    required this.id,
    required this.fullName,
    required this.addressLine1,
    this.addressLine2,
    required this.city,
    required this.country,
    required this.phone,
  });

  factory BillingAddress.fromJson(Map<String, dynamic> json) {
    return BillingAddress(
      id: json['id'] ?? 0,
      fullName: json['full_name'] ?? '',
      addressLine1: json['address_line_1'] ?? '',
      addressLine2: json['address_line_2'],
      city: json['city'] ?? '',
      country: json['country'] ?? '',
      phone: json['phone'] ?? '',
    );
  }
}

class DeliveryMethod {
  final int id;
  final String name;
  final String cost;
  final int deliveryTimeInDays;
  final String description;
  final String? createdAt;
  final String? updatedAt;

  DeliveryMethod({
    required this.id,
    required this.name,
    required this.cost,
    required this.deliveryTimeInDays,
    required this.description,
    this.createdAt,
    this.updatedAt,
  });

  factory DeliveryMethod.fromJson(Map<String, dynamic> json) {
    return DeliveryMethod(
      id: json['id'],
      name: json['name'],
      cost: json['cost'],
      deliveryTimeInDays: json['delivery_time_in_days'],
      description: json['description'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}

class PaymentMethod {
  final int id;
  final String? customer;
  final String paymentType;
  final String provider;
  final String? accountNumber;
  final bool isDefault;

  PaymentMethod({
    required this.id,
    this.customer,
    required this.paymentType,
    required this.provider,
    this.accountNumber,
    required this.isDefault,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      id: json['id'],
      customer: json['customer'],
      paymentType: json['payment_type'],
      provider: json['provider'],
      accountNumber: json['account_number'],
      isDefault: json['is_default'],
    );
  }
}

class Store {
  final int id;
  final String name;
  final String address;
  final String phoneNumber;
  final String city;
  final String state;
  final String country;

  Store({
    required this.id,
    required this.name,
    required this.address,
    required this.phoneNumber,
    required this.city,
    required this.state,
    required this.country,
  });

  factory Store.fromJson(Map<String, dynamic> json) {
    return Store(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      country: json['country'] ?? '',
    );
  }
}