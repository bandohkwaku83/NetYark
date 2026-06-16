
import 'package:netyark/utils/image_url.dart';

class Product {
  final int id;
  final String name;
  final String slug;
  final String excerpt;
  final String description;
  final double price;
  final int salePercentage;
  final double salePrice;
  final String saleStart;
  final String saleEnd;
  final int stockQuantity;
  final String isActive;
  final String isFeatured;
  final String isBestseller;
  final String image;
  final String status;
  final bool isInStock;
  bool isFavorite;
  final List<ProductVariant>? variants;

  Product({
    required this.id,
    required this.name,
    required this.slug,
    required this.excerpt,
    required this.description,
    required this.price,
    required this.salePercentage,
    required this.salePrice,
    required this.saleStart,
    required this.saleEnd,
    required this.stockQuantity,
    required this.isActive,
    required this.isFeatured,
    required this.isBestseller,
    required this.image,
    required this.status,
    required this.isInStock,
    required this.isFavorite,
    this.variants,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      excerpt: json['excerpt'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      salePercentage: json['sale_percentage'] ?? 0,
      salePrice: (json['sale_price'] ?? 0.0).toDouble(),
      saleStart: json['sale_start'] ?? '',
      saleEnd: json['sale_end'] ?? '',
      stockQuantity: json['stock_quantity'] ?? 0,
      isActive: json['is_active'] ?? 'No',
      isFeatured: json['is_featured'] ?? 'No',
      isBestseller: json['is_bestseller'] ?? 'No',
      image: normalizeBackendImageUrl(json['image']),
      status: json['status'] ?? '',
      isInStock: json['is_in_stock'] ?? false,
      isFavorite: json['is_favorite'] ?? false,
      variants: json['variants'] != null
          ? (json['variants'] as List)
              .map((v) => ProductVariant.fromJson(v))
              .toList()
          : null,
    );
  }
}

class ProductVariant {
  final int? id;
  final String sku;
  final double price;
  final int salePercentage;
  final double salePrice;
  final int quantity;
  final List<Attribute> attributes;
  final bool isInStock;

  ProductVariant({
    this.id,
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
      id: json['id'],
      sku: json['sku'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      salePercentage: json['sale_percentage'] ?? 0,
      salePrice: (json['sale_price'] ?? 0.0).toDouble(),
      quantity: json['quantity'] ?? 0,
      attributes: json['attributes'] != null
          ? (json['attributes'] as List)
              .map((a) => Attribute.fromJson(a))
              .toList()
          : [],
      isInStock: json['is_in_stock'] ?? false,
    );
  }
}

class Attribute {
  final String name;
  final String value;

  Attribute({
    required this.name,
    required this.value,
  });

  factory Attribute.fromJson(Map<String, dynamic> json) {
    return Attribute(
      name: json['name'] ?? '',
      value: json['value'] ?? '',
    );
  }
}