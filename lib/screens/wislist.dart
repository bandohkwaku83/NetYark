import 'package:flutter/material.dart';
import 'package:netyark/api_service/token.dart';
import 'package:netyark/utils/error_messages.dart';
import 'package:netyark/utils/auth_utils.dart';
import 'package:netyark/widgets/main_screen.dart';
import 'package:netyark/widgets/responsive.dart';
import 'package:netyark/model/product.dart';
import 'package:netyark/screens/landing_page/sign_in.dart';
import 'package:netyark/screens/product_details/wishlist_provider.dart';
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/widgets/product_card.dart';
import 'package:provider/provider.dart';

class FavoriteProductsPage extends StatefulWidget {
  const FavoriteProductsPage({super.key});

  @override
  State<FavoriteProductsPage> createState() => _FavoriteProductsPageState();
}

class _FavoriteProductsPageState extends State<FavoriteProductsPage> {
  bool _needsAuth = false;

  Future<void> _loadWishlist({bool forceRefresh = false}) async {
    if (!await AuthUtils.isLoggedIn) {
      if (mounted) setState(() => _needsAuth = true);
      return;
    }
    if (mounted) setState(() => _needsAuth = false);
    await context.read<WishlistProvider>().loadWishlist(forceRefresh: forceRefresh);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadWishlist());
  }

  Future<void> _refreshWishlist() async {
    await _loadWishlist(forceRefresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final wishlistProvider = context.watch<WishlistProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wishlist'),
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop(true);
          },
          icon: const Icon(Icons.arrow_back),
          style: IconButton.styleFrom(
            shape: CircleBorder(side: BorderSide(width: 0.2)),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshWishlist,
          ),
        ],
      ),
      body: wishlistProvider.isLoading &&
              wishlistProvider.wishlist.isEmpty &&
              !_needsAuth
          ? const Center(child: CircularProgressIndicator.adaptive())
          : _needsAuth || _isAuthError(wishlistProvider.error)
              ? _buildSignInView(theme)
              : wishlistProvider.error != null
                  ? _buildErrorView(theme, wishlistProvider.error!)
                  : wishlistProvider.wishlist.isEmpty
                      ? _buildEmptyWishlistView(colorScheme)
                      : _buildWishlistGridView(wishlistProvider.wishlist),
    );
  }

  bool _isAuthError(String? error) => AuthUtils.isAuthError(error);

  Widget _buildSignInView(ThemeData theme) {
    return Center(
      child: Padding(
        padding: horizontalPadding(context),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'images/favorite.png',
              height: emptyStateImageHeight(context),
            ),
            SizedBox(height: sectionSpacing(context)),
            Text(
              'Please sign in to view your wishlist',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: bodyFontSize(context)),
            ),
            SizedBox(height: sectionSpacing(context)),
            GestureDetector(
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LoginScreen(),
                  ),
                );
                if (mounted) _loadWishlist();
              },
              child: Text(
                'Sign in',
                style: theme.textTheme.bodyLarge!.copyWith(
                  color: Colors.red,
                  decoration: TextDecoration.underline,
                  decorationColor: Colors.red,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(ThemeData theme, String error) {
    if (_isAuthError(error)) {
      return _buildSignInView(theme);
    }

    return Center(
      child: Padding(
        padding: EdgeInsets.all(defaultPadding(context)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              ErrorMessages.forSnackBar(error),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _refreshWishlist,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyWishlistView(ColorScheme colorScheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'images/favorite.png',
            height: emptyStateImageHeight(context),
          ),
          SizedBox(height: sectionSpacing(context)),
          Text(
            'No favorites yet',
            style: TextStyle(
              fontSize: emptyStateTitleFontSize(context),
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: smallSpacing(context)),
          TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MainNavigationWrapper(
                  startIndex: 0,
                  isGuest: AuthService.isGuestMode,
                ),
              ),
            ),
            child: Text(
              'Browse Products',
              style: TextStyle(
                color: colorScheme.primary,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWishlistGridView(List<Product> products) {
    final hp = horizontalPadding(context);
    final spacing = sectionSpacing(context);
    final wishlistProvider = context.watch<WishlistProvider>();
    final isMovingAll = wishlistProvider.isMovingAllToCart;

    return RefreshIndicator(
      onRefresh: _refreshWishlist,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(hp.left, spacing, hp.right, spacing),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'My Wishlist',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Chip(label: Text('${products.length} Items')),
                    ],
                  ),
                  SizedBox(height: smallSpacing(context)),
                  // Prominent "Move all to cart" button – always visible when there are items
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        foregroundColor: Colors.white,
                        disabledForegroundColor: Colors.white,
                      ),
                      onPressed: isMovingAll
                          ? null
                          : () async {
                              final success =
                                  await wishlistProvider.moveAllToCart();
                              if (mounted) {
                                showCustomSnackbar(
                                  context: context,
                                  type: success
                                      ? SnackbarType.success
                                      : SnackbarType.error,
                                  message: success
                                      ? 'All items moved to cart'
                                      : ErrorMessages.forSnackBar(
                                          wishlistProvider.error ?? ''),
                                );
                              }
                            },
                      icon: isMovingAll
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator.adaptive(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Icon(Icons.shopping_cart_outlined, size: 20),
                      label: Text(
                        isMovingAll
                            ? 'Moving to cart…'
                            : 'Move all to cart (${products.length} items)',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: hp,
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: gridCrossAxisCount(context),
                mainAxisSpacing: gridMainAxisSpacing(context),
                crossAxisSpacing: gridCrossAxisSpacing(context),
                childAspectRatio: gridChildAspectRatioWithAction(context),
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => _WishlistCardWithMove(
                  product: products[index],
                  onFavoriteChanged: _refreshWishlist,
                  onMoveToCart: () async {
                    final success = await wishlistProvider.moveToCart(
                      products[index].id,
                    );
                    if (mounted) {
                      showCustomSnackbar(
                        context: context,
                        type:
                            success ? SnackbarType.success : SnackbarType.error,
                        message: success
                            ? 'Added to cart'
                            : ErrorMessages.forSnackBar(
                                wishlistProvider.error ?? ''),
                      );
                    }
                  },
                ),
                childCount: products.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Wishlist item: product card + "Move to cart" button.
class _WishlistCardWithMove extends StatelessWidget {
  final Product product;
  final VoidCallback onFavoriteChanged;
  final VoidCallback onMoveToCart;

  const _WishlistCardWithMove({
    required this.product,
    required this.onFavoriteChanged,
    required this.onMoveToCart,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Expanded(
            child: ProductCard(
          product: product,
          onFavoriteChanged: onFavoriteChanged,
        )),
        SizedBox(height: smallSpacing(context)),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onMoveToCart,
            icon: const Icon(Icons.shopping_cart_outlined, size: 18),
            label: const Text('Move to cart'),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: smallSpacing(context)),
            ),
          ),
        ),
      ],
    );
  }
}
