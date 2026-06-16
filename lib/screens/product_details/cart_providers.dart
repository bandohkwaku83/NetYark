import 'package:flutter/material.dart';
import 'package:netyark/api_service/cart.dart';
import 'package:netyark/utils/error_messages.dart';
import 'package:netyark/screens/product_details/cart._item.dart';

class CartProvider with ChangeNotifier {
  final CartService _cartService = CartService();

  bool _isLoading = false;
  String? _errorMessage;
  int _cartItemCount = 0;
  List<CartItem> _cartItems = [];
  final Set<String> _selectedItemKeys = {};

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get cartItemCount => _cartItemCount;
  List<CartItem> get cartItems => _cartItems;

  static String _itemKey(int productId, int? variantId) =>
      variantId != null ? '${productId}_$variantId' : '$productId';

  bool isItemSelected(int productId, int? variantId) =>
      _selectedItemKeys.contains(_itemKey(productId, variantId));

  void toggleItemSelection(int productId, int? variantId) {
    final key = _itemKey(productId, variantId);
    if (_selectedItemKeys.contains(key)) {
      _selectedItemKeys.remove(key);
    } else {
      _selectedItemKeys.add(key);
    }
    notifyListeners();
  }

  /// Total price of all cart items.
  double get totalPrice => _cartItems.fold(
        0.0,
        (sum, item) {
          final variant = item.variant;
          final price = variant != null
              ? (variant.salePrice > 0 ? variant.salePrice : variant.price)
              : item.product.price;
          return sum + (item.quantity * price);
        },
      );

  /// Total price of selected items only (for checkout).
  double get selectedTotalPrice => _cartItems.fold(
        0.0,
        (sum, item) {
          if (!isItemSelected(item.product.id, item.variant?.id)) return sum;
          final variant = item.variant;
          final price = variant != null
              ? (variant.salePrice > 0 ? variant.salePrice : variant.price)
              : item.product.price;
          return sum + (item.quantity * price);
        },
      );

  int get selectedItemCount => _cartItems
      .where((item) => isItemSelected(item.product.id, item.variant?.id))
      .length;

  List<CartItem> _parseCartData(dynamic data) {
    if (data == null) return [];
    List<dynamic> cartData;
    if (data is List) {
      cartData = data;
    } else if (data is Map && data['cart_items'] != null) {
      cartData = data['cart_items'] is List ? data['cart_items'] : [];
    } else {
      return [];
    }
    return cartData
        .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> addToCart(
    int productId,
    int quantity,
    int? variantId, {
    bool buyNow = false,
    int? billingAddressId,
    int? deliveryMethodId,
    int? paymentMethodId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _cartService.addToCart(
        productId: productId,
        quantity: quantity,
        productVariantId: variantId,
        buyNow: buyNow ? 1 : 0,
        billingAddressId: billingAddressId ?? 1,
        deliveryMethodId: deliveryMethodId ?? 1,
        paymentMethodId: paymentMethodId ?? 1,
      );

      if (result['success'] == true) {
        _cartItemCount++;
        await fetchCart();
      } else {
        _errorMessage = ErrorMessages.snackbarFromLooseMap(result);
      }
    } catch (e) {
      _errorMessage = ErrorMessages.forSnackBar(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchCart() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _cartService.getCart();
      if (data['success'] == true || data['data'] != null) {
        _cartItems = _parseCartData(data['data']);
        _cartItemCount = _cartItems.length;
        // Default: all items selected
        _selectedItemKeys.clear();
        for (final item in _cartItems) {
          _selectedItemKeys.add(_itemKey(item.product.id, item.variant?.id));
        }
      } else {
        _errorMessage = ErrorMessages.snackbarFromLooseMap(
          data,
          fallback: ErrorMessages.loadData,
        );
      }
    } catch (e) {
      _errorMessage = ErrorMessages.forSnackBar(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> removeItem(int productId, int? variantId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _cartService.removeFromCart(
        productId: productId,
        productVariantId: variantId,
      );

      if (result['success'] == true) {
        _cartItemCount = _cartItemCount > 0 ? _cartItemCount - 1 : 0;
        await fetchCart();
      } else {
        _errorMessage = ErrorMessages.snackbarFromLooseMap(result);
      }
    } catch (e) {
      _errorMessage = ErrorMessages.forSnackBar(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update quantity for a cart line (product + variant). Uses remove then add with new quantity.
  Future<void> updateQuantity(int productId, int? variantId, int newQuantity) async {
    if (newQuantity < 1) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final removeResult = await _cartService.removeFromCart(
        productId: productId,
        productVariantId: variantId,
      );
      if (removeResult['success'] != true) {
        _errorMessage = ErrorMessages.snackbarFromLooseMap(
          removeResult,
          fallback: 'Failed to update',
        );
        return;
      }
      final addResult = await _cartService.addToCart(
        productId: productId,
        quantity: newQuantity,
        productVariantId: variantId,
      );
      if (addResult['success'] != true) {
        _errorMessage = ErrorMessages.snackbarFromLooseMap(
          addResult,
          fallback: 'Failed to update',
        );
      }
      await fetchCart();
    } catch (e) {
      _errorMessage = ErrorMessages.forSnackBar(e.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
