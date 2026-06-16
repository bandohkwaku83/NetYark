import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:netyark/api_service/base_url.dart';
import 'package:netyark/api_service/token.dart';
import 'package:netyark/utils/auth_utils.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/widgets/main_screen.dart';
import 'package:netyark/widgets/responsive.dart';
import 'package:netyark/screens/checkout_screen.dart';
import 'package:netyark/screens/landing_page/sign_in.dart';
import 'package:netyark/screens/product_details/cart._item.dart';
import 'package:netyark/screens/product_details/cart_providers.dart';
import 'package:netyark/widgets/product_card.dart';
import 'package:provider/provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _needsAuth = false;

  Future<void> _loadCart() async {
    if (!await AuthUtils.isLoggedIn) {
      if (mounted) setState(() => _needsAuth = true);
      return;
    }
    if (mounted) setState(() => _needsAuth = false);
    context.read<CartProvider>().fetchCart();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadCart());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final cartProvider = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Cart'),
      ),
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          horizontalPaddingValue(context),
          sectionSpacing(context),
          horizontalPaddingValue(context),
          sectionSpacing(context),
        ),
        child: Column(
          children: [
            Expanded(
              child: cartProvider.isLoading && !_needsAuth
                  ? const Center(child: CircularProgressIndicator.adaptive())
                  : _needsAuth || _isAuthError(cartProvider.errorMessage)
                      ? _buildSignInPrompt(theme)
                      : cartProvider.cartItems.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    'images/cart.png',
                                    height: emptyStateImageHeight(context),
                                  ),
                                  SizedBox(height: sectionSpacing(context)),
                                  Text(
                                    'Your cart is empty',
                                    style: TextStyle(
                                      fontSize: emptyStateTitleFontSize(context),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: smallSpacing(context)),
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              MainNavigationWrapper(
                                            startIndex: 0,
                                            isGuest: AuthService.isGuestMode,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      'Start shopping',
                                      style: TextStyle(
                                        color: colorScheme.primary,
                                        fontSize: bodyFontSize(context),
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : CustomScrollView(
                              slivers: [
                                SliverList(
                                  delegate: SliverChildBuilderDelegate(
                                    (context, index) {
                                      final cartItem =
                                          cartProvider.cartItems[index];
                                      return Column(
                                        children: [
                                          CartItemWidget(
                                            cartItem: cartItem,
                                            isSelected:
                                                cartProvider.isItemSelected(
                                              cartItem.product.id,
                                              cartItem.variant?.id,
                                            ),
                                            onSelectionChanged: () {
                                              context
                                                  .read<CartProvider>()
                                                  .toggleItemSelection(
                                                    cartItem.product.id,
                                                    cartItem.variant?.id,
                                                  );
                                            },
                                            onRemove: () {
                                              context
                                                  .read<CartProvider>()
                                                  .removeItem(
                                                    cartItem.product.id,
                                                    cartItem.variant?.id,
                                                  );
                                            },
                                            onQuantityChanged: (newQty) {
                                              context
                                                  .read<CartProvider>()
                                                  .updateQuantity(
                                                    cartItem.product.id,
                                                    cartItem.variant?.id,
                                                    newQty,
                                                  );
                                            },
                                          ),
                                          kDivider,
                                        ],
                                      );
                                    },
                                    childCount: cartProvider.cartItems.length,
                                  ),
                                ),
                                ..._buildSimilarProductsSlivers(context),
                              ],
                            ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: cartProvider.cartItems.isNotEmpty
          ? Container(
              padding: EdgeInsets.all(sectionSpacing(context)),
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total\nGhc ${cartProvider.selectedTotalPrice.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  kHorizontalMedSpace,
                  Expanded(
                    flex: 5,
                    child: AuthService.isGuestMode
                        ? AppButton(
                            text: 'Sign in to checkout',
                            onPressed: cartProvider.selectedItemCount > 0
                                ? () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const LoginScreen(),
                                      ),
                                    );
                                    if (mounted) _loadCart();
                                  }
                                : null,
                          )
                        : AppButton(
                            text: 'Checkout',
                            onPressed: cartProvider.selectedItemCount > 0
                                ? () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const CheckoutScreen(),
                                      ),
                                    );
                                  }
                                : null,
                          ),
                  ),
                ],
              ),
            )
          : null,
    );
  }

  bool _isAuthError(String? msg) => AuthUtils.isAuthError(msg);

  Widget _buildSignInPrompt(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset('images/cart.png', height: 150),
          kVerticalMedSpace,
          Text(
            'Sign in to view your cart',
            style: theme.textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LoginScreen(),
                ),
              );
              if (mounted) _loadCart();
            },
            child: Text(
              'Sign in or create account',
              style: theme.textTheme.bodyMedium?.copyWith(
                decoration: TextDecoration.underline,
                decorationColor: Colors.red,
                color: Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSimilarProductsSlivers(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();
    final similarProducts = cartProvider.cartItems
        .expand((item) => item.similarProducts)
        .toSet()
        .toList();
    if (similarProducts.isEmpty) return [];

    final theme = Theme.of(context);
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.only(top: sectionSpacing(context)),
          child: Text(
            'Similar Products',
            style: theme.textTheme.titleMedium,
          ),
        ),
      ),
      SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: gridCrossAxisCount(context),
          mainAxisSpacing: gridMainAxisSpacing(context),
          crossAxisSpacing: gridCrossAxisSpacing(context),
          childAspectRatio: gridChildAspectRatio(context),
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            return ProductCard(
              product: similarProducts[index],
              onFavoriteChanged: () {},
            );
          },
          childCount: similarProducts.length,
        ),
      ),
    ];
  }
}

class CartItemWidget extends StatelessWidget {
  final CartItem cartItem;
  final bool isSelected;
  final VoidCallback onSelectionChanged;
  final VoidCallback onRemove;
  final void Function(int newQuantity) onQuantityChanged;

  const CartItemWidget({
    super.key,
    required this.cartItem,
    required this.isSelected,
    required this.onSelectionChanged,
    required this.onRemove,
    required this.onQuantityChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    context.watch<CartProvider>();

    final quantity = cartItem.quantity;
    final hasVariant = cartItem.variant != null;

    final price = hasVariant
        ? (cartItem.variant!.salePrice > 0
            ? cartItem.variant!.salePrice
            : cartItem.variant!.price)
        : cartItem.product.price;

    final originalPrice = hasVariant
        ? cartItem.variant!.price
        : cartItem.product.price;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(
          value: isSelected,
          onChanged: (_) => onSelectionChanged(),
          fillColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return colorScheme.secondary;
            }
            return Colors.white;
          }),
          checkColor: Colors.white,
          side: const BorderSide(color: Colors.grey),
        ),
        const SizedBox(width: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CachedNetworkImage(
            imageUrl: cartItem.product.image,
            httpHeaders: apiAssetRequestHeaders(cartItem.product.image),
            height: 100,
            width: 100,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              color: Colors.grey[200],
              child: const Center(child: CircularProgressIndicator.adaptive()),
            ),
            errorWidget: (context, url, error) => Container(
              color: Colors.grey[200],
              child: const Center(
                child: Icon(Icons.broken_image, color: Colors.grey),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                cartItem.product.name,
                style: theme.textTheme.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (hasVariant) ...[
                const SizedBox(height: 4),
                Text(
                  cartItem.variant!.attributes
                      .map((a) => '${a.name}: ${a.value}')
                      .join(', '),
                  style: theme.textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    'Ghc${price.toStringAsFixed(2)}',
                    style: theme.textTheme.bodyLarge,
                  ),
                  if (price < originalPrice) ...[
                    const SizedBox(width: 8),
                    Text(
                      'Ghc${originalPrice.toStringAsFixed(2)}',
                      style: theme.textTheme.bodyLarge!.copyWith(
                        color: Colors.grey,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove, size: 18),
                          onPressed: quantity <= 1
                              ? null
                              : () => onQuantityChanged(quantity - 1),
                          style: IconButton.styleFrom(
                            padding: const EdgeInsets.all(6),
                            minimumSize: const Size(32, 32),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            '$quantity',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add, size: 18),
                          onPressed: quantity >= (hasVariant
                                  ? cartItem.variant!.quantity
                                  : cartItem.product.stockQuantity)
                              ? null
                              : () => onQuantityChanged(quantity + 1),
                          style: IconButton.styleFrom(
                            padding: const EdgeInsets.all(6),
                            minimumSize: const Size(32, 32),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(
                      Icons.delete,
                      size: 20,
                      color: Colors.red,
                    ),
                    onPressed: onRemove,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
