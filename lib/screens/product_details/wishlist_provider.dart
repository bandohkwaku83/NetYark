import 'package:flutter/material.dart';
import 'package:netyark/model/product.dart';
import 'package:netyark/api_service/wishlist_service.dart';

class WishlistProvider extends ChangeNotifier {
  final WishlistService _wishlistService;
  List<Product> _wishlist = [];
  bool _isLoading = false;
  bool _isMovingAllToCart = false;
  String? _error;
  final Map<int, bool> _processingStates = {};

  WishlistProvider(this._wishlistService);

  List<Product> get wishlist => _wishlist;
  bool get isLoading => _isLoading;

  bool get isMovingAllToCart => _isMovingAllToCart;
  String? get error => _error;
  bool isProcessing(int productId) => _processingStates[productId] ?? false;

  Future<void> loadWishlist({bool forceRefresh = false}) async {
    if (_isLoading && !forceRefresh) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newWishlist = await _wishlistService.getWishlist();
      if (!_listEquals(_wishlist, newWishlist)) {
        _wishlist = newWishlist;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          notifyListeners();
        });
      }
    } catch (e) {
      _error = e.toString();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners(); // Post-frame notification for error state
      });
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool _listEquals(List<Product> a, List<Product> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id) return false;
    }
    return true;
  }

  Future<bool> toggleWishlist(int productId) async {
    final isFavorite = isProductFavorite(productId);
    _processingStates[productId] = true;
    notifyListeners();

    try {
      final success =
          await _wishlistService.toggleWishlist(productId, !isFavorite);
      if (success) {
        if (isFavorite) {
          _wishlist.removeWhere((product) => product.id == productId);
        } else {
          await loadWishlist();
        }
        return true;
      }
      return false;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _processingStates.remove(productId);
      notifyListeners();
    }
  }

  bool isProductFavorite(int productId) {
    return _wishlist.any((product) => product.id == productId);
  }

  Future<bool> moveToCart(int productId) async {
    _processingStates[productId] = true;
    notifyListeners();
    try {
      final result = await _wishlistService.moveWishlistToCart(productId);
      if (result['success'] == true) {
        return true;
      }
      _error = result['message'];
      return false;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _processingStates.remove(productId);
      notifyListeners();
    }
  }

  Future<bool> moveAllToCart() async {
    if (_wishlist.isEmpty) return true;
    _isMovingAllToCart = true;
    notifyListeners();
    try {
      final ids = _wishlist.map((p) => p.id).toList();
      final result = await _wishlistService.moveAllWishlistToCart(ids);
      if (result['success'] == true) {
        _wishlist.clear();
        return true;
      }
      _error = result['message'];
      return false;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isMovingAllToCart = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
