import 'package:netyark/model/product.dart';

class Attribute {
  final String name;
  final String value;

  Attribute({required this.name, required this.value});

  factory Attribute.fromJson(Map<String, dynamic> json) {
    return Attribute(
      name: json['name'] ?? '',
      value: json['value'] ?? '',
    );
  }
}

class ProductVariant {
  final int id;
  final String sku;
  final double price;
  final int salePercentage;
  final double salePrice;
  final int quantity;
  final List<Attribute> attributes;
  final bool isInStock;

  ProductVariant({
    required this.id,
    required this.sku,
    required this.price,
    required this.salePercentage,
    required this.salePrice,
    required this.quantity,
    required this.attributes,
    required this.isInStock,
  });

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      id: json['id'] ?? 0,
      sku: json['sku'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      salePercentage: json['sale_percentage'] ?? 0,
      salePrice: (json['sale_price'] ?? 0.0).toDouble(),
      quantity: json['quantity'] ?? 0,
      attributes: (json['attributes'] as List<dynamic>?)
              ?.map((attr) => Attribute.fromJson(attr))
              .toList() ??
          [],
      isInStock: json['is_in_stock'] ?? false,
    );
  }
}

class CartItem {
  final int quantity;
  final Product product;
  final ProductVariant? variant;
  final List<Product> similarProducts;

  CartItem({
    required this.quantity,
    required this.product,
    this.variant,
    required this.similarProducts,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      quantity: json['quantity'] ?? 0,
      product: Product.fromJson(json['product'] ?? {}),
      variant: json['variant'] != null
          ? ProductVariant.fromJson(json['variant'])
          : null,
      similarProducts: (json['similar_products'] as List<dynamic>?)
              ?.map((prod) => Product.fromJson(prod))
              .toList() ??
          [],
    );
  }
}
