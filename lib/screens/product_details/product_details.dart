import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:netyark/api_service/base_url.dart';
import 'package:netyark/api_service/product_details_service.dart';
import 'package:netyark/api_service/token.dart';
import 'package:netyark/utils/auth_utils.dart';
import 'package:netyark/utils/error_messages.dart';
import 'package:netyark/utils/product_details_cache.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/widgets/main_screen.dart';
import 'package:netyark/model/product.dart';
import 'package:netyark/screens/product_details/buy_now_bottomsheet.dart';
import 'package:netyark/screens/product_details/cart_providers.dart';
import 'package:netyark/screens/product_details/wishlist_provider.dart';
import 'package:netyark/widgets/responsive.dart';
import 'package:netyark/widgets/scaffold_with_navbar.dart';
import 'package:provider/provider.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productSlug;
  final VoidCallback onFavoriteChanged;
  final Product product;

  /// When true, back button pops to root (Home) instead of previous screen.
  final bool popToRootOnBack;

  const ProductDetailScreen({
    super.key,
    required this.productSlug,
    required this.onFavoriteChanged,
    required this.product,
    this.popToRootOnBack = false,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  Product? product;
  int quantity = 1;
  int _currentIndex = 0;
  bool isLoading = true;
  String? errorMessage;
  ProductVariant? selectedVariant;
  List<String> productImages = [];
  bool _isProcessing = false;
  bool _cartBusy = false;
  bool _isSilentRefresh = false;

  @override
  void initState() {
    super.initState();
    _loadFromCacheThenRefresh();
  }

  void _applyProductData(Product p) {
    product = p;
    productImages = p.image.isNotEmpty ? [p.image] : [];
    if (p.variants?.isNotEmpty == true) {
      selectedVariant = p.variants!.first;
    } else {
      selectedVariant = null;
    }
  }

  /// Load from cache first (instant UI), then silent refresh from API.
  Future<void> _loadFromCacheThenRefresh() async {
    final cached = ProductDetailsCache.get(widget.productSlug);
    if (cached != null && mounted) {
      setState(() {
        _applyProductData(cached);
        isLoading = false;
      });
      _silentRefresh();
      return;
    }
    await fetchProductDetails();
  }

  /// Silent refresh: fetch in background and update when ready. No loading/error UI.
  Future<void> _silentRefresh() async {
    if (_isSilentRefresh) return;
    _isSilentRefresh = true;
    try {
      final apiService = ProductApiService();
      final response = await apiService.fetchProductDetails(widget.productSlug);
      final productData = response['data'];
      final p = Product.fromJson(productData);
      if (mounted) {
        ProductDetailsCache.set(widget.productSlug, p);
        setState(() {
          _applyProductData(p);
        });
      }
    } catch (_) {
      // Keep showing cached data; ignore silent refresh errors
    } finally {
      if (mounted) _isSilentRefresh = false;
    }
  }

  Future<void> fetchProductDetails() async {
    try {
      final apiService = ProductApiService();
      final response = await apiService.fetchProductDetails(widget.productSlug);
      final productData = response['data'];
      final p = Product.fromJson(productData);
      if (mounted) {
        setState(() {
          _applyProductData(p);
          ProductDetailsCache.set(widget.productSlug, p);
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = ErrorMessages.forSnackBar(e.toString());
          isLoading = false;
        });
      }
    }
  }

  Future<void> _toggleFavorite(BuildContext context, bool isFavorite) async {
    if (_isProcessing) return;

    if (!await AuthUtils.isLoggedIn) {
      _showSignInPrompt(context, 'Sign in to add to wishlist');
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final success = await context.read<WishlistProvider>().toggleWishlist(
            widget.product.id,
          );

      if (success) {
        widget.onFavoriteChanged();
      } else {
        showCustomSnackbar(
          context: context,
          type: SnackbarType.error,
          message: ErrorMessages.tryAgain,
        );
      }
    } catch (e) {
      showCustomSnackbar(
        context: context,
        type: SnackbarType.error,
        message: ErrorMessages.forSnackBar(e.toString()),
      );
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  void _showSignInPrompt(BuildContext context, String message) {
    showCustomSnackbar(
      context: context,
      type: SnackbarType.error,
      message: message,
    );
  }

  Future<void> _addToCart() async {
    if (product == null) return;

    if (!await AuthUtils.isLoggedIn) {
      _showSignInPrompt(context, 'Sign in to add to cart');
      return;
    }

    setState(() => _cartBusy = true);
    try {
      int? variantId =
          (product!.variants?.isNotEmpty == true && selectedVariant != null)
              ? selectedVariant!.id
              : null;

      await context.read<CartProvider>().addToCart(
            product!.id,
            quantity,
            variantId,
          );

      if (mounted) {
        showProductAddedDialog(context);
        Future.delayed(const Duration(seconds: 2), () {
          Navigator.of(context).pop();
        });
      }
    } catch (_) {
      if (mounted) {
        showCustomSnackbar(
            context: context,
            type: SnackbarType.error,
            message: ErrorMessages.tryAgain);
      }
    } finally {
      if (mounted) setState(() => _cartBusy = false);
    }
  }

  Future<void> _buyNowWithAutoCart() async {
    if (product == null) return;

    if (!await AuthUtils.isLoggedIn) {
      _showSignInPrompt(context, 'Sign in to buy now');
      return;
    }

    setState(() => _cartBusy = true);
    try {
      int? variantId =
          (product!.variants?.isNotEmpty == true && selectedVariant != null)
              ? selectedVariant!.id
              : null;

      await context.read<CartProvider>().addToCart(
            product!.id,
            quantity,
            variantId,
          );

      if (mounted) {
        _showBuyNowModal(context);
      }
    } catch (_) {
      if (mounted) {
        showCustomSnackbar(
            context: context,
            type: SnackbarType.error,
            message: ErrorMessages.tryAgain);
      }
    } finally {
      if (mounted) setState(() => _cartBusy = false);
    }
  }

  void _showImagePreview(BuildContext context, int initialIndex) {
    showDialog(
      context: context,
      builder: (context) => ImagePreviewDialog(
        images: productImages,
        initialIndex: initialIndex,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final wishlistProvider = context.watch<WishlistProvider>();
    final isFavorite = wishlistProvider.isProductFavorite(widget.product.id);

    // If still loading (no cache): show shimmer
    if (isLoading) {
      return _maybePopScope(
        Scaffold(
          backgroundColor: Colors.white,
          body: ProductDetailShimmer(
            onRetry: fetchProductDetails,
          ),
        ),
      );
    }

    // If error occurred
    if (errorMessage != null) {
      return _maybePopScope(
        Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(ErrorMessages.forSnackBar(errorMessage)),
                ElevatedButton(
                  onPressed: fetchProductDetails,
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // If no product was fetched
    if (product == null) {
      return _maybePopScope(
        Scaffold(
          backgroundColor: Colors.white,
          body: const Center(child: Text('No product data')),
        ),
      );
    }

    // Safe: product is guaranteed non-null now
    double displayPrice;
    double originalPrice;
    int stockQuantity;
    bool isInStock;

    if (product!.variants?.isNotEmpty == true && selectedVariant != null) {
      displayPrice = selectedVariant!.salePrice > 0
          ? selectedVariant!.salePrice
          : selectedVariant!.price;
      originalPrice = selectedVariant!.price;
      stockQuantity = selectedVariant!.quantity;
      isInStock = selectedVariant!.isInStock;
    } else {
      displayPrice =
          product!.salePrice > 0 ? product!.salePrice : product!.price;
      originalPrice = product!.price;
      stockQuantity = product!.stockQuantity;
      isInStock = product!.isInStock;
    }

    return _maybePopScope(
      AppScaffoldWithNav(
        currentIndex: 0,
        onTabChange: (index) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => MainNavigationWrapper(
                startIndex: index,
                isGuest: AuthService.isGuestMode,
              ),
            ),
          );
        },
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: horizontalPadding(context),
                  child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        IconButton(
                                          onPressed: () {
                                            if (widget.popToRootOnBack) {
                                              Navigator.popUntil(
                                                context,
                                                (route) => route.isFirst,
                                              );
                                            } else {
                                              Navigator.pop(context);
                                            }
                                          },
                                          icon: const Icon(Icons.arrow_back),
                                          style: IconButton.styleFrom(
                                            shape: CircleBorder(
                                                side: BorderSide(width: 0.2)),
                                          ),
                                        ),
                                        const Spacer(),
                                        if (product!.status.isNotEmpty)
                                          _buildTag(product!.status,
                                              _getStatusColor(product!.status)),
                                        if (displayPrice < originalPrice)
                                          _buildTag(
                                            '${((originalPrice - displayPrice) / originalPrice * 100).toInt()}% off',
                                            const Color(0xFF176448),
                                          ),
                                        const Spacer(),
                                        GestureDetector(
                                          onTap: _isProcessing
                                              ? null
                                              : () => _toggleFavorite(
                                                  context, isFavorite),
                                          child: CircleAvatar(
                                            backgroundColor:
                                                Colors.white.withAlpha(50),
                                            radius: 16,
                                            child: Icon(
                                              _isProcessing
                                                  ? Icons.favorite_outlined
                                                  : isFavorite
                                                      ? Icons.favorite
                                                      : Icons.favorite_border,
                                              color: _isProcessing
                                                  ? Colors.grey
                                                  : isFavorite
                                                      ? Colors.red
                                                      : Colors.black,
                                              size: 18,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    Center(
                                      child: Column(
                                        children: [
                                          GestureDetector(
                                            onTap: () => _showImagePreview(
                                                context, _currentIndex),
                                            child: CarouselSlider(
                                              options: CarouselOptions(
                                                viewportFraction: 1.0,
                                                autoPlay: true,
                                                enlargeCenterPage: false,
                                                aspectRatio: 15 / 15,
                                                onPageChanged: (index, reason) {
                                                  setState(() {
                                                    _currentIndex = index;
                                                  });
                                                },
                                              ),
                                              items:
                                                  productImages.map((imageUrl) {
                                                return Builder(
                                                  builder:
                                                      (BuildContext context) {
                                                    return Container(
                                                      width: double.infinity,
                                                      decoration: BoxDecoration(
                                                        color: Colors.black,
                                                      ),
                                                      child: CachedNetworkImage(
                                                        imageUrl: imageUrl,
                                                        httpHeaders:
                                                            apiAssetRequestHeaders(
                                                                imageUrl),
                                                        fit: BoxFit.cover,
                                                        width: double.infinity,
                                                        height: double.infinity,
                                                        placeholder:
                                                            (context, url) =>
                                                                Container(
                                                          color:
                                                              Colors.grey[200],
                                                          child: const Center(
                                                              child:
                                                                  CircularProgressIndicator.adaptive()),
                                                        ),
                                                        errorWidget: (context,
                                                                url, error) =>
                                                            Container(
                                                          color:
                                                              Colors.grey[200],
                                                          child: const Center(
                                                            child: Icon(
                                                                Icons
                                                                    .broken_image,
                                                                color: Colors
                                                                    .grey),
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                );
                                              }).toList(),
                                            ),
                                          ),
                                          if (productImages.length > 1)
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: List.generate(
                                                productImages.length,
                                                (index) => Container(
                                                  margin: const EdgeInsets
                                                      .symmetric(horizontal: 4),
                                                  width: 8,
                                                  height: 8,
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color:
                                                        _currentIndex == index
                                                            ? Colors.black
                                                            : Colors.grey,
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      product!.name,
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Text(
                                          'Ghc${displayPrice.toStringAsFixed(2)}',
                                          style: const TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        if (displayPrice < originalPrice) ...[
                                          const SizedBox(width: 8),
                                          Text(
                                            'Ghc${originalPrice.toStringAsFixed(2)}',
                                            style: const TextStyle(
                                              decoration:
                                                  TextDecoration.lineThrough,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    if (product!.variants?.isNotEmpty ==
                                        true) ...[
                                      const Text(
                                        'Select Variant',
                                        style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        children:
                                            product!.variants!.map((variant) {
                                          bool isSelected =
                                              selectedVariant == variant;
                                          return ChoiceChip(
                                            label: Text(variant.attributes
                                                .map((a) =>
                                                    "${a.name}: ${a.value}")
                                                .join(", ")),
                                            selected: isSelected,
                                            onSelected: (selected) {
                                              setState(() {
                                                selectedVariant = variant;
                                                quantity = 1;
                                              });
                                            },
                                          );
                                        }).toList(),
                                      )
                                    ] else ...[
                                      const Text(
                                        'Variant: Default',
                                        style: TextStyle(
                                            fontSize: 14, color: Colors.grey),
                                      ),
                                    ],
                                    kDivider,
                                    Text(
                                      'Quantity (Stock: $stockQuantity)',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                            color: Colors.grey.shade300),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.remove),
                                            onPressed: () {
                                              setState(() {
                                                if (quantity > 1) quantity--;
                                              });
                                            },
                                            padding: const EdgeInsets.all(8),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 16),
                                            child: Text(
                                              '$quantity',
                                              style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w500),
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.add),
                                            onPressed: () {
                                              setState(() {
                                                if (quantity < stockQuantity) {
                                                  quantity++;
                                                }
                                              });
                                            },
                                            padding: const EdgeInsets.all(8),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Icon(Iconsax.box_1,
                                            color: colorScheme.primary),
                                        const SizedBox(width: 8),
                                        Text(
                                          isInStock
                                              ? 'In stock'
                                              : 'Out of stock',
                                          style: theme.textTheme.bodyLarge!
                                              .copyWith(
                                                  color: colorScheme.primary),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Icon(
                                            Icons.local_shipping_outlined),
                                        const SizedBox(width: 8),
                                        Text(
                                          "Standard delivery",
                                          style: theme.textTheme.bodyLarge,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(Icons.location_on_outlined),
                                        const SizedBox(width: 8),
                                        Text(
                                          "In-store pickup available",
                                          style: theme.textTheme.bodyLarge,
                                        ),
                                      ],
                                    ),
                                    kVerticalMedSpace,
                                    ExpansionTile(
                                      tilePadding: EdgeInsets.zero,
                                      title: const Text(
                                        "About this item",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                      initiallyExpanded: true,
                                      children: [
                                        Text(
                                          product!.description.isNotEmpty
                                              ? product!.description
                                              : 'No description available',
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: horizontalPaddingValue(context),
                                  vertical: 20.0),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.shade200,
                                    blurRadius: 4,
                                    offset: const Offset(0, -2),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: AppButton(
                                      text: "Buy now",
                                      onPressed: isInStock && !_cartBusy
                                          ? _buyNowWithAutoCart
                                          : null,
                                      type: ButtonType.outline,
                                      state: _cartBusy
                                          ? ButtonState.loading
                                          : ButtonState.defaultState,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: AppButton(
                                      text: 'Add to cart',
                                      onPressed: isInStock && !_cartBusy
                                          ? _addToCart
                                          : null,
                                      state: _cartBusy
                                          ? ButtonState.loading
                                          : ButtonState.defaultState,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
        ),
      ),
    );
  }

  Widget _maybePopScope(Widget child) {
    if (!widget.popToRootOnBack) return child;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.popUntil(context, (route) => route.isFirst);
        }
      },
      child: child,
    );
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case "On Sale":
        return const Color(0xFFDF1C41);
      case "Popular":
        return const Color(0xFFF17B2C);
      case "New":
        return const Color(0xFF176448);
      case "Out of Stock":
        return Colors.grey;
      default:
        return Colors.transparent;
    }
  }

  void _showBuyNowModal(BuildContext context) {
    showModalBottomSheet(
      isScrollControlled: true,
      showDragHandle: true,
      enableDrag: false,
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => BuyNowBottomSheet(
        product: product!,
        quantity: quantity,
        productVariant: selectedVariant,
      ),
    );
  }
}

/// Shimmer placeholder that mirrors the product detail layout.
class ProductDetailShimmer extends StatelessWidget {
  final VoidCallback? onRetry;

  const ProductDetailShimmer({super.key, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: SingleChildScrollView(
        padding: horizontalPadding(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App bar row
            Row(
              children: [
                _shimmerBox(48, 48, borderRadius: 24),
                const Spacer(),
                _shimmerBox(60, 28, borderRadius: 14),
                const Spacer(),
                _shimmerBox(32, 32, borderRadius: 16),
              ],
            ),
            const SizedBox(height: 16),
            // Image area
            AspectRatio(
              aspectRatio: 15 / 15,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Title
            _shimmerBox(220, 20, borderRadius: 4),
            const SizedBox(height: 8),
            // Price
            _shimmerBox(120, 24, borderRadius: 4),
            const SizedBox(height: 12),
            // Variant label
            _shimmerBox(100, 16, borderRadius: 4),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(
                3,
                (_) => _shimmerBox(90, 36, borderRadius: 18),
              ),
            ),
            const SizedBox(height: 16),
            kDivider,
            // Quantity label
            _shimmerBox(160, 16, borderRadius: 4),
            const SizedBox(height: 8),
            _shimmerBox(140, 48, borderRadius: 8),
            const SizedBox(height: 12),
            _shimmerBox(80, 18, borderRadius: 4),
            const SizedBox(height: 8),
            _shimmerBox(180, 18, borderRadius: 4),
            const SizedBox(height: 4),
            _shimmerBox(200, 18, borderRadius: 4),
            kVerticalMedSpace,
            // About this item
            _shimmerBox(140, 24, borderRadius: 4),
            const SizedBox(height: 12),
            _shimmerBox(double.infinity, 14, borderRadius: 4),
            const SizedBox(height: 6),
            _shimmerBox(double.infinity, 14, borderRadius: 4),
            const SizedBox(height: 6),
            _shimmerBox(280, 14, borderRadius: 4),
          ],
        ),
      ),
    );
  }

  Widget _shimmerBox(double width, double height, {double borderRadius = 4}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

// Image Preview Dialog
class ImagePreviewDialog extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const ImagePreviewDialog({
    super.key,
    required this.images,
    required this.initialIndex,
  });

  @override
  State<ImagePreviewDialog> createState() => _ImagePreviewDialogState();
}

class _ImagePreviewDialogState extends State<ImagePreviewDialog> {
  late int _currentIndex;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.black,
      insetPadding: EdgeInsets.zero,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // Image viewer
            PageView.builder(
              controller: _pageController,
              itemCount: widget.images.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                return InteractiveViewer(
                  panEnabled: true,
                  minScale: 0.5,
                  maxScale: 3.0,
                  child: Center(
                    child: CachedNetworkImage(
                      imageUrl: widget.images[index],
                      httpHeaders: apiAssetRequestHeaders(
                          widget.images[index]),
                      fit: BoxFit.contain,
                      placeholder: (context, url) => Container(
                        color: Colors.grey[900],
                        child: const Center(
                          child: CircularProgressIndicator.adaptive(
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey[900],
                        child: const Center(
                          child: Icon(
                            Icons.broken_image,
                            color: Colors.white,
                            size: 50,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),

            // Close button
            Positioned(
              top: MediaQuery.of(context).padding.top + 16,
              right: 16,
              child: IconButton(
                icon: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 30,
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ),

            // Image counter
            if (widget.images.length > 1)
              Positioned(
                top: MediaQuery.of(context).padding.top + 16,
                left: 16,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_currentIndex + 1}/${widget.images.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),

            // Thumbnail indicators (for multiple images)
            if (widget.images.length > 1)
              Positioned(
                bottom: MediaQuery.of(context).padding.bottom + 20,
                left: 0,
                right: 0,
                child: Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: widget.images.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () {
                          _pageController.animateToPage(
                            index,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        },
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: _currentIndex == index
                                  ? Colors.white
                                  : Colors.transparent,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: CachedNetworkImage(
                              imageUrl: widget.images[index],
                              httpHeaders: apiAssetRequestHeaders(
                                  widget.images[index]),
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: Colors.grey[800],
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: Colors.grey[800],
                                child: const Icon(
                                  Icons.broken_image,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

void showProductAddedDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        width: 250,
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(50),
          borderRadius: BorderRadius.circular(32),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_outline,
              size: 72,
              color: Colors.white,
            ),
            const SizedBox(height: 16),
            const Text(
              "Product added\nto cart",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
