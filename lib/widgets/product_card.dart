import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:netyark/api_service/base_url.dart';
import 'package:netyark/utils/auth_utils.dart';
import 'package:netyark/utils/error_messages.dart';
import 'package:netyark/model/product.dart';
import 'package:netyark/screens/product_details/product_details.dart';
import 'package:netyark/screens/product_details/wishlist_provider.dart';
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/widgets/responsive.dart';
import 'package:provider/provider.dart';

class ProductCard extends StatefulWidget {
  final Product product;
  final VoidCallback onFavoriteChanged;
  final bool popToRootOnBack;

  const ProductCard({
    super.key,
    required this.product,
    required this.onFavoriteChanged,
    this.popToRootOnBack = false,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _isProcessing = false;

  String get _productStatus {
    if (widget.product.stockQuantity <= 0) return "Out of Stock";
    if (widget.product.isFeatured == "Yes") return "Featured";
    if (widget.product.isBestseller == "Yes") return "Best Seller";
    if (widget.product.salePrice > 0 &&
        widget.product.salePrice < widget.product.price) {
      return "On Sale";
    }
    return "";
  }

  Color get _statusColor {
    switch (_productStatus) {
      case "On Sale":
        return Colors.orange;
      case "Featured":
        return Colors.red;
      case "Best Seller":
        return Colors.blue;
      case "Out of Stock":
        return Colors.grey;
      default:
        return Colors.black;
    }
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final isOutOfStock = widget.product.stockQuantity <= 0;
    final wishlistProvider = context.watch<WishlistProvider>();
    final isFavorite = wishlistProvider.isProductFavorite(widget.product.id);
    final spacing = smallSpacing(context);

    return GestureDetector(
      onTap: () {
        if (widget.product.slug.isNotEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => Material(
                color: Colors.white,
                child: ProductDetailScreen(
                  productSlug: widget.product.slug,
                  onFavoriteChanged: widget.onFavoriteChanged,
                  product: widget.product,
                  popToRootOnBack: widget.popToRootOnBack,
                ),
              ),
            ),
          );
        }
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          return Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[300]!, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.max,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                        child: CachedNetworkImage(
                          imageUrl: widget.product.image,
                          httpHeaders:
                              apiAssetRequestHeaders(widget.product.image),
                          width: w,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: Colors.grey[200],
                            child: const Center(
                              child: CircularProgressIndicator.adaptive(),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: Colors.grey[200],
                            child: const Center(
                              child:
                                  Icon(Icons.broken_image, color: Colors.grey),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: spacing * 0.67,
                        right: spacing * 0.67,
                        child: GestureDetector(
                          onTap: _isProcessing
                              ? null
                              : () => _toggleFavorite(context, isFavorite),
                          child: CircleAvatar(
                            backgroundColor: Colors.white.withAlpha(90),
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
                      ),
                      if (_productStatus.isNotEmpty)
                        Positioned(
                          bottom: 0,
                          left: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _statusColor,
                              borderRadius: const BorderRadius.only(
                                bottomLeft: Radius.circular(12),
                                topRight: Radius.circular(12),
                              ),
                            ),
                            child: Text(
                              _productStatus,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(height: spacing * 0.33),
                      Text(
                        widget.product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isOutOfStock ? Colors.grey : Colors.black,
                        ),
                      ),
                      SizedBox(height: spacing * 0.33),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              "GHS ${widget.product.salePrice > 0 ? widget.product.salePrice : widget.product.price}",
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color:
                                    isOutOfStock ? Colors.grey : Colors.black,
                              ),
                            ),
                          ),
                          if (widget.product.salePrice > 0) ...[
                            SizedBox(width: spacing * 0.4),
                            Text(
                              "GHS ${widget.product.price}",
                              style: const TextStyle(
                                decoration: TextDecoration.lineThrough,
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _toggleFavorite(BuildContext context, bool isFavorite) async {
    if (_isProcessing) return;

    if (!await AuthUtils.isLoggedIn) {
      showCustomSnackbar(
        context: context,
        type: SnackbarType.error,
        message: 'Sign in to add to wishlist',
      );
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
          message: 'Failed to update wishlist',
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
}
