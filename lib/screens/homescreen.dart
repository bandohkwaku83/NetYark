import 'dart:async';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:netyark/api_service/base_url.dart';
import 'package:netyark/api_service/home_section_service.dart';
import 'package:netyark/api_service/token.dart';
import 'package:netyark/utils/error_messages.dart';
import 'package:netyark/utils/home_data_cache.dart';
import 'package:netyark/utils/auth_utils.dart';
import 'package:netyark/api_service/wishlist_service.dart';
import 'package:netyark/widgets/main_screen.dart';
import 'package:netyark/widgets/responsive.dart';
import 'package:netyark/model/product.dart';
import 'package:netyark/utils/image_url.dart';
import 'package:netyark/screens/browse_screen.dart';
import 'package:netyark/widgets/product_card.dart';
import 'package:flutter/services.dart';

class HomeScreen extends StatefulWidget {
  final bool isGuest;

  final VoidCallback? onNavigateToBrowseTab;
  const HomeScreen({
    super.key,
    required this.isGuest,
    this.onNavigateToBrowseTab,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  List<Product> featuredProducts = [];
  List<Product> latestProducts = [];
  List<Product> flashSaleProducts = [];
  List<Product> bestSellingProducts = [];
  List<Map<String, dynamic>> categoriesWithProducts = [];
  bool isLoading = true;
  String? errorMessage;
  final WishlistService _wishlistService = WishlistService();

  final List<Map<String, String>> carouselItems = [
    {"image": "images/top banner 1.jpeg"},
    {"image": "images/top banner 2.jpeg"},
    {"image": "images/top banner 3.jpeg"},
    {"image": "images/top banner 4.jpeg"},
  ];

  final ScrollController _scrollController = ScrollController();
  Timer? _flashSaleTimer;
  String _flashSaleTimeRemaining = '';

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ));
    if (HomeDataCache.hasData) {
      _applyCachedData();
      fetchHomeData(showLoading: false);
    } else {
      fetchHomeData(showLoading: true);
    }
    _startFlashSaleTimer();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _flashSaleTimer?.cancel();
    super.dispose();
  }

  void _startFlashSaleTimer() {
    _flashSaleTimer?.cancel();
    _flashSaleTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateFlashSaleTimer();
    });
    _updateFlashSaleTimer();
  }

  void _updateFlashSaleTimer() {
    if (!mounted) return;
    if (flashSaleProducts.isEmpty) {
      setState(() {
        _flashSaleTimeRemaining = '';
      });
      return;
    }

    // Find the earliest sale end time from flash sale products
    DateTime? earliestSaleEnd;
    for (var product in flashSaleProducts) {
      if (product.saleEnd.isNotEmpty) {
        try {
          final saleEnd = DateTime.parse(product.saleEnd);
          if (earliestSaleEnd == null || saleEnd.isBefore(earliestSaleEnd)) {
            earliestSaleEnd = saleEnd;
          }
        } catch (e) {}
      }
    }

    if (earliestSaleEnd == null) {
      if (mounted) setState(() => _flashSaleTimeRemaining = 'Sale Active');
      return;
    }

    final now = DateTime.now();
    final difference = earliestSaleEnd.difference(now);

    if (difference.isNegative) {
      if (mounted) setState(() => _flashSaleTimeRemaining = 'Sale Ended');
      return;
    }

    final hours = difference.inHours;
    final minutes = difference.inMinutes.remainder(60);
    final seconds = difference.inSeconds.remainder(60);

    if (mounted) {
      setState(() {
        _flashSaleTimeRemaining = '${hours}h : ${minutes}m : ${seconds}s';
      });
    }
  }

  void _applyCachedData() {
    final data = HomeDataCache.data;
    if (data == null || !mounted) return;
    _applyData(data, const {});
  }

  void _applyData(Map<String, dynamic> data, Set<int> wishlistIds) {
    if (!mounted) return;
    setState(() {
      featuredProducts = (data['featured_products'] as List? ?? []).map((json) {
        final product = Product.fromJson(json);
        product.isFavorite = wishlistIds.contains(product.id);
        return product;
      }).toList();

      latestProducts = (data['latest_products'] as List? ?? []).map((json) {
        final product = Product.fromJson(json);
        product.isFavorite = wishlistIds.contains(product.id);
        return product;
      }).toList();

      flashSaleProducts =
          (data['flash_sale_products'] as List? ?? []).map((json) {
        final product = Product.fromJson(json);
        product.isFavorite = wishlistIds.contains(product.id);
        return product;
      }).toList();

      bestSellingProducts =
          (data['best_selling_products'] as List? ?? []).map((json) {
        final product = Product.fromJson(json);
        product.isFavorite = wishlistIds.contains(product.id);
        return product;
      }).toList();

      categoriesWithProducts = (data['categories_with_products'] as List? ?? [])
          .map((category) => {
                'name': category['name'] as String? ?? '',
                'image': normalizeBackendImageUrl(category['image']),
                'slug': category['slug'] as String? ?? '',
                'products': (category['products'] as List? ?? []).map((json) {
                  final product = Product.fromJson(json);
                  product.isFavorite = wishlistIds.contains(product.id);
                  return product;
                }).toList(),
              })
          .toList();

      isLoading = false;
      errorMessage = null;
    });
  }

  Future<void> fetchHomeData({bool showLoading = true}) async {
    if (showLoading && mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final apiService = HomeApiService();
      final response = await apiService.fetchHomeData();
      if (!mounted) return;
      final data = response['data'];

      if (data == null) {
        throw Exception('Invalid response: No data field');
      }

      HomeDataCache.setData(data);

      Set<int> wishlistIds = {};
      if (await AuthUtils.isLoggedIn) {
        try {
          final wishlist = await _wishlistService.getWishlist();
          wishlistIds = wishlist.map((p) => p.id).toSet();
        } catch (_) {
          // Wishlist fetch failed, continue with empty
        }
      }
      if (!mounted) return;

      _applyData(data, wishlistIds);
    } catch (e, _) {
      if (!mounted) return;
      setState(() {
        errorMessage = ErrorMessages.forSnackBar(e.toString());
        isLoading = false;
      });
    }
  }

  void _navigateToCategoryProducts(String categorySlug, String categoryName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BrowseScreen(
          initialCategorySlug: categorySlug,
          popToHomeOnBack: true,
        ),
      ),
    );
  }

  void _navigateToProductList(String title, List<Product> products) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          final hp = horizontalPadding(context);
          return Scaffold(
            appBar: AppBar(
              title: Text(title),
              leading: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                style: IconButton.styleFrom(
                  shape: CircleBorder(side: BorderSide(width: 0.2)),
                ),
              ),
            ),
            body: GridView.builder(
              padding: EdgeInsets.fromLTRB(
                hp.left,
                sectionSpacing(context),
                hp.right,
                sectionSpacing(context),
              ),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: gridCrossAxisCount(context),
                mainAxisSpacing: gridMainAxisSpacing(context),
                crossAxisSpacing: gridCrossAxisSpacing(context),
                childAspectRatio: gridChildAspectRatio(context),
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                return ProductCard(
                  product: products[index],
                  onFavoriteChanged: _onFavoriteChanged,
                );
              },
            ),
          );
        },
      ),
    );
  }

  void _onFavoriteChanged() {
    // Optimize: Only update wishlist status without full refetch
    _updateWishlistStatus();
  }

  Future<void> _updateWishlistStatus() async {
    if (!await AuthUtils.isLoggedIn) return;

    try {
      final wishlist = await _wishlistService.getWishlist();
      if (!mounted) return;
      final wishlistIds = wishlist.map((p) => p.id).toSet();

      setState(() {
        // Update favorite status for all products
        for (var product in featuredProducts) {
          product.isFavorite = wishlistIds.contains(product.id);
        }
        for (var product in latestProducts) {
          product.isFavorite = wishlistIds.contains(product.id);
        }
        for (var product in flashSaleProducts) {
          product.isFavorite = wishlistIds.contains(product.id);
        }
        for (var product in bestSellingProducts) {
          product.isFavorite = wishlistIds.contains(product.id);
        }
        for (var category in categoriesWithProducts) {
          final products = category['products'] as List<Product>;
          for (var product in products) {
            product.isFavorite = wishlistIds.contains(product.id);
          }
        }
      });
    } catch (_) {
      fetchHomeData(showLoading: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final mq = mediaQuery(context);
    final padding = mq.padding;
    final hp = horizontalPadding(context);
    final carouselMax = padding.top + carouselMaxHeight(context);
    final carouselMin = padding.top + 56;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: isLoading
            ? const Center(child: CircularProgressIndicator.adaptive())
            : errorMessage != null
                ? _buildErrorWidget()
                : RefreshIndicator(
                    onRefresh: () => fetchHomeData(showLoading: false),
                    child: CustomScrollView(
                      controller: _scrollController,
                      slivers: [
                        SliverPersistentHeader(
                          pinned: true,
                          delegate: _CarouselHeaderDelegate(
                            carouselItems: carouselItems,
                            padding: padding,
                            maxExtent: carouselMax,
                            minExtent: carouselMin,
                            avatarRadius: headerAvatarRadius(context),
                            horizontalPaddingValue:
                                horizontalPaddingValue(context),
                            onPageChanged: (index) {
                              setState(() {
                                _currentIndex = index;
                              });
                            },
                            onSearchTap: () {
                              if (widget.onNavigateToBrowseTab != null) {
                                widget.onNavigateToBrowseTab!();
                              } else {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const BrowseScreen(),
                                  ),
                                );
                              }
                            },
                            onProfileTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => MainNavigationWrapper(
                                    startIndex: 4,
                                    isGuest: AuthService.isGuestMode,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        // Dots indicator
                        SliverToBoxAdapter(
                          child: Container(
                            color: Colors.white,
                            padding: EdgeInsets.symmetric(
                                vertical: smallSpacing(context)),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children:
                                  List.generate(carouselItems.length, (index) {
                                bool isActive = _currentIndex == index;
                                final size = isActive
                                    ? carouselDotSizeActive(context)
                                    : carouselDotSizeInactive(context);
                                return Container(
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  width: size,
                                  height: size,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isActive
                                        ? colorScheme.primary
                                        : Colors.grey,
                                  ),
                                );
                              }),
                            ),
                          ),
                        ),

                        // Rest of the content
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: hp,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: sectionSpacing(context)),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Shop by category",
                                      style: TextStyle(
                                          fontSize:
                                              sectionTitleFontSize(context),
                                          fontWeight: FontWeight.bold),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                MainNavigationWrapper(
                                              startIndex: 1,
                                              isGuest: AuthService.isGuestMode,
                                            ),
                                          ),
                                        );
                                      },
                                      child: Text(
                                        'View All',
                                        style: theme.textTheme.labelLarge!
                                            .copyWith(
                                          decoration: TextDecoration.underline,
                                          color: colorScheme.primary,
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                                SizedBox(height: smallSpacing(context)),
                                SizedBox(
                                  height: categoryListHeight(context),
                                  child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: categoriesWithProducts.length,
                                    itemBuilder: (context, index) {
                                      final category =
                                          categoriesWithProducts[index];
                                      final radius =
                                          categoryAvatarRadius(context);
                                      return GestureDetector(
                                        onTap: () {
                                          _navigateToCategoryProducts(
                                            category['slug'] as String,
                                            category['name'] as String,
                                          );
                                        },
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal:
                                                  smallSpacing(context)),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              CircleAvatar(
                                                backgroundColor:
                                                    Colors.grey[200],
                                                radius: radius,
                                                child: (category['image']
                                                                as String?)
                                                            ?.isNotEmpty ==
                                                        true
                                                    ? ClipOval(
                                                        child:
                                                            CachedNetworkImage(
                                                          imageUrl:
                                                              category['image']
                                                                  as String,
                                                          httpHeaders:
                                                              apiAssetRequestHeaders(
                                                                  category['image']
                                                                      as String),
                                                          width: radius * 2,
                                                          height: radius * 2,
                                                          fit: BoxFit.cover,
                                                          placeholder:
                                                              (context, url) =>
                                                                  const Center(
                                                            child:
                                                                CircularProgressIndicator.adaptive(
                                                                    strokeWidth:
                                                                        2),
                                                          ),
                                                          errorWidget: (context,
                                                                  url, error) =>
                                                              const Icon(
                                                            Icons.category,
                                                            color: Colors.grey,
                                                            size: 30,
                                                          ),
                                                        ),
                                                      )
                                                    : const Icon(
                                                        Icons.category,
                                                        color: Colors.grey,
                                                        size: 30,
                                                      ),
                                              ),
                                              SizedBox(
                                                  height:
                                                      smallSpacing(context) *
                                                          0.5),
                                              SizedBox(
                                                width: categoryLabelMaxWidth(
                                                    context),
                                                child: Text(
                                                  category['name'] as String? ??
                                                      'Category',
                                                  textAlign: TextAlign.center,
                                                  style: const TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w500),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                Divider(color: Colors.grey.shade400),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Featured Products",
                                      style: TextStyle(
                                          fontSize:
                                              sectionTitleFontSize(context),
                                          fontWeight: FontWeight.bold),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        _navigateToProductList(
                                            "Featured Products",
                                            featuredProducts);
                                      },
                                      child: Text(
                                        'View All',
                                        style: theme.textTheme.labelLarge!
                                            .copyWith(
                                          decoration: TextDecoration.underline,
                                          color: colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                featuredProducts.isEmpty
                                    ? _buildEmptyState(
                                        'No featured products available')
                                    : GridView.builder(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount:
                                              gridCrossAxisCount(context),
                                          mainAxisSpacing:
                                              gridMainAxisSpacing(context),
                                          crossAxisSpacing:
                                              gridCrossAxisSpacing(context),
                                          childAspectRatio:
                                              gridChildAspectRatio(context),
                                        ),
                                        itemCount: featuredProducts.length,
                                        itemBuilder: (context, index) {
                                          return ProductCard(
                                            product: featuredProducts[index],
                                            onFavoriteChanged:
                                                _onFavoriteChanged,
                                          );
                                        },
                                      ),
                                Divider(color: Colors.grey.shade400),
                                SizedBox(height: sectionSpacing(context)),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Latest Products",
                                      style: TextStyle(
                                          fontSize:
                                              sectionTitleFontSize(context),
                                          fontWeight: FontWeight.bold),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        _navigateToProductList(
                                            "Latest Products", latestProducts);
                                      },
                                      child: Text(
                                        'View All',
                                        style: theme.textTheme.labelLarge!
                                            .copyWith(
                                          decoration: TextDecoration.underline,
                                          color: colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                latestProducts.isEmpty
                                    ? _buildEmptyState(
                                        'No latest products available')
                                    : GridView.builder(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount:
                                              gridCrossAxisCount(context),
                                          mainAxisSpacing:
                                              gridMainAxisSpacing(context),
                                          crossAxisSpacing:
                                              gridCrossAxisSpacing(context),
                                          childAspectRatio:
                                              gridChildAspectRatio(context),
                                        ),
                                        itemCount: latestProducts.length,
                                        itemBuilder: (context, index) {
                                          return ProductCard(
                                            product: latestProducts[index],
                                            onFavoriteChanged:
                                                _onFavoriteChanged,
                                          );
                                        },
                                      ),
                                SizedBox(height: smallSpacing(context)),
                                Divider(color: Colors.grey.shade400),
                                Row(
                                  children: [
                                    Text('Flash Sale',
                                        style: theme.textTheme.headlineLarge),
                                    if (_flashSaleTimeRemaining.isNotEmpty) ...[
                                      SizedBox(
                                          width: smallSpacing(context) + 4),
                                      Container(
                                        decoration: BoxDecoration(
                                          color: Colors.red.withAlpha(50),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Text(
                                            _flashSaleTimeRemaining,
                                            style: theme.textTheme.labelLarge!
                                                .copyWith(color: Colors.red),
                                          ),
                                        ),
                                      ),
                                    ],
                                    const Spacer(),
                                    GestureDetector(
                                      onTap: () {
                                        _navigateToProductList(
                                            "Flash Sale", flashSaleProducts);
                                      },
                                      child: Text(
                                        'View All',
                                        style: theme.textTheme.labelLarge!
                                            .copyWith(
                                          decoration: TextDecoration.underline,
                                          color: colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                flashSaleProducts.isEmpty
                                    ? _buildEmptyState(
                                        'No flash sale products available')
                                    : GridView.builder(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount:
                                              gridCrossAxisCount(context),
                                          mainAxisSpacing:
                                              gridMainAxisSpacing(context),
                                          crossAxisSpacing:
                                              gridCrossAxisSpacing(context),
                                          childAspectRatio:
                                              gridChildAspectRatio(context),
                                        ),
                                        itemCount: flashSaleProducts.length,
                                        itemBuilder: (context, index) {
                                          return ProductCard(
                                            product: flashSaleProducts[index],
                                            onFavoriteChanged:
                                                _onFavoriteChanged,
                                          );
                                        },
                                      ),
                                Divider(color: Colors.grey.shade400),
                                SizedBox(height: sectionSpacing(context)),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Best Selling",
                                      style: TextStyle(
                                          fontSize:
                                              sectionTitleFontSize(context),
                                          fontWeight: FontWeight.bold),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        _navigateToProductList("Best Selling",
                                            bestSellingProducts);
                                      },
                                      child: Text(
                                        'View All',
                                        style: theme.textTheme.labelLarge!
                                            .copyWith(
                                          decoration: TextDecoration.underline,
                                          color: colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                bestSellingProducts.isEmpty
                                    ? _buildEmptyState(
                                        'No best selling products available')
                                    : GridView.builder(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount:
                                              gridCrossAxisCount(context),
                                          mainAxisSpacing:
                                              gridMainAxisSpacing(context),
                                          crossAxisSpacing:
                                              gridCrossAxisSpacing(context),
                                          childAspectRatio:
                                              gridChildAspectRatio(context),
                                        ),
                                        itemCount: bestSellingProducts.length,
                                        itemBuilder: (context, index) {
                                          return ProductCard(
                                            product: bestSellingProducts[index],
                                            onFavoriteChanged:
                                                _onFavoriteChanged,
                                          );
                                        },
                                      ),
                                Divider(color: Colors.grey.shade400),
                                SizedBox(height: sectionSpacing(context)),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Category with Products",
                                      style: TextStyle(
                                          fontSize:
                                              sectionTitleFontSize(context),
                                          fontWeight: FontWeight.bold),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        _navigateToProductList(
                                            "Category with Products",
                                            categoriesWithProducts
                                                .expand((category) =>
                                                    category['products']
                                                        as List<Product>)
                                                .toList());
                                      },
                                      child: Text(
                                        'View All',
                                        style: theme.textTheme.labelLarge!
                                            .copyWith(
                                          decoration: TextDecoration.underline,
                                          color: colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                categoriesWithProducts.isEmpty
                                    ? _buildEmptyState(
                                        'No category products available')
                                    : GridView.builder(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount:
                                              gridCrossAxisCount(context),
                                          mainAxisSpacing:
                                              gridMainAxisSpacing(context),
                                          crossAxisSpacing:
                                              gridCrossAxisSpacing(context),
                                          childAspectRatio:
                                              gridChildAspectRatio(context),
                                        ),
                                        itemCount:
                                            categoriesWithProducts.length,
                                        itemBuilder: (context, index) {
                                          final category =
                                              categoriesWithProducts[index];
                                          final products = category['products']
                                              as List<Product>;

                                          if (products.isNotEmpty) {
                                            return ProductCard(
                                              product: products[0],
                                              onFavoriteChanged:
                                                  _onFavoriteChanged,
                                            );
                                          } else {
                                            return const SizedBox.shrink();
                                          }
                                        },
                                      ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Oops! Something went wrong',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              ErrorMessages.forSnackBar(errorMessage),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => fetchHomeData(),
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32.0),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 48,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CarouselHeaderDelegate extends SliverPersistentHeaderDelegate {
  final List<Map<String, String>> carouselItems;
  final EdgeInsets padding;
  final double _maxExtent;
  final double _minExtent;
  final double avatarRadius;
  final double horizontalPaddingValue;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onSearchTap;
  final VoidCallback onProfileTap;

  _CarouselHeaderDelegate({
    required this.carouselItems,
    required this.padding,
    required double maxExtent,
    required double minExtent,
    required this.avatarRadius,
    required this.horizontalPaddingValue,
    required this.onPageChanged,
    required this.onSearchTap,
    required this.onProfileTap,
  })  : _maxExtent = maxExtent,
        _minExtent = minExtent;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    final w = MediaQuery.of(context).size.width;
    final hp = EdgeInsets.symmetric(horizontal: horizontalPaddingValue);
    final progress = (shrinkOffset / (_maxExtent - _minExtent)).clamp(0.0, 1.0);
    final isCollapsed = progress > 0.5;
    final carouselOpacity = 1.0 - (progress * 0.85);

    return Stack(
      children: [
        // Carousel with gradient overlay for readability
        Positioned.fill(
          child: Opacity(
            opacity: carouselOpacity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CarouselSlider(
                  options: CarouselOptions(
                    height: double.infinity,
                    viewportFraction: 1.0,
                    autoPlay: true,
                    enlargeCenterPage: false,
                    autoPlayInterval: const Duration(seconds: 3),
                    autoPlayAnimationDuration:
                        const Duration(milliseconds: 800),
                    pauseAutoPlayOnTouch: true,
                    onPageChanged: (index, reason) => onPageChanged(index),
                  ),
                  items: carouselItems.map((item) {
                    return Builder(
                      builder: (BuildContext context) {
                        return Container(
                          width: w,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(item["image"]!),
                              fit: BoxFit.cover,
                              alignment: Alignment.topCenter,
                            ),
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
                // Gradient overlay so search bar and logo stay readable
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: padding.top + 140,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.25),
                          Colors.black.withOpacity(0.08),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Collapsed state: clean app bar background
        if (isCollapsed)
          Positioned.fill(
            child: Container(
              color: Colors.white,
              child: null,
            ),
          ),
        if (isCollapsed)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: 1,
              color: Colors.grey.withOpacity(0.2),
            ),
          ),
        // Top row: when expanded = logo centered above; when collapsed = logo left, search, avatar in one row
        Positioned(
          top: padding.top,
          left: 0,
          right: 0,
          child: Padding(
            padding: hp,
            child: isCollapsed
                ? Row(
                    children: [
                      Image.asset(
                        'images/yark_logo.png',
                        width: 32,
                        height: 32,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(width: horizontalPaddingValue * 0.5),
                      Expanded(
                        child: GestureDetector(
                          onTap: onSearchTap,
                          child: AbsorbPointer(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(28),
                              ),
                              child: TextField(
                                decoration: InputDecoration(
                                  hintText: "Search laptop, headset, etc...",
                                  prefixIcon: Icon(
                                    Icons.search,
                                    color: Colors.grey[600],
                                    size: 22,
                                  ),
                                  filled: true,
                                  fillColor: Colors.transparent,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(28),
                                    borderSide: BorderSide.none,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: horizontalPaddingValue * 0.5),
                      GestureDetector(
                        onTap: onProfileTap,
                        child: CircleAvatar(
                          radius: avatarRadius * 0.8,
                          backgroundColor: Colors.white,
                          backgroundImage:
                              const AssetImage('images/profile.png'),
                        ),
                      ),
                    ],
                  )
                : SizedBox(
                    height: 50,
                    child: Center(
                      child: Image.asset(
                        'images/yark_logo.png',
                        width: 50,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
          ),
        ),
        // Search bar + avatar row (expanded only – logo is in row when collapsed)
        if (!isCollapsed)
          Positioned(
            top: padding.top + 50,
            left: 0,
            right: 0,
            child: Padding(
              padding: hp,
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: GestureDetector(
                      onTap: onSearchTap,
                      child: AbsorbPointer(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.95),
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.06),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: "Search laptop, headset, etc...",
                              prefixIcon: Icon(
                                Icons.search,
                                color: Colors.grey[600],
                                size: 22,
                              ),
                              filled: true,
                              fillColor: Colors.transparent,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(28),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: horizontalPaddingValue * 0.5),
                  GestureDetector(
                    onTap: onProfileTap,
                    child: CircleAvatar(
                      radius: avatarRadius,
                      backgroundColor: Colors.white,
                      backgroundImage: const AssetImage('images/profile.png'),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  @override
  double get maxExtent => _maxExtent;

  @override
  double get minExtent => _minExtent;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    if (oldDelegate is! _CarouselHeaderDelegate) return true;
    final o = oldDelegate;
    return o._maxExtent != _maxExtent ||
        o._minExtent != _minExtent ||
        o.avatarRadius != avatarRadius ||
        o.horizontalPaddingValue != horizontalPaddingValue;
  }
}
