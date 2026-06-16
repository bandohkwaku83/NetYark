import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:netyark/api_service/base_url.dart';
import 'package:netyark/api_service/category_service.dart';
import 'package:netyark/api_service/search_product.dart';
import 'package:netyark/model/product.dart';
import 'package:netyark/utils/image_url.dart';
import 'package:netyark/widgets/product_card.dart';
import 'package:netyark/utils/error_messages.dart';
import 'package:netyark/widgets/responsive.dart';

class BrowseScreen extends StatefulWidget {
  final String? initialCategorySlug;

  /// When true, back returns to Home (e.g. when opened from Shop by category).
  final bool popToHomeOnBack;

  const BrowseScreen({
    super.key,
    this.initialCategorySlug,
    this.popToHomeOnBack = false,
  });

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ProductApiService _apiService = ProductApiService();
  final CategoryApiService _categoryService = CategoryApiService();

  List<String> recentSearches = [];
  List<dynamic> products = [];
  List<dynamic> categories = [];
  bool isLoading = false;
  bool isLoadingCategories = false;
  bool hasError = false;
  bool hasCategoriesError = false;
  Timer? _debounce;

  // Filter variables
  String? selectedCategorySlug;
  bool? isFeaturedOnly;
  double? minPrice;
  double? maxPrice;

  final List<double> priceOptions = [
    0,
    100,
    200,
    300,
    400,
    500,
    600,
    700,
    800,
    900,
    1000
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_performSearch);

    // Set initial category if provided
    if (widget.initialCategorySlug != null) {
      selectedCategorySlug = widget.initialCategorySlug;
      fetchCategoryProducts(widget.initialCategorySlug!);
    } else {
      fetchProducts();
    }

    fetchCategories();
  }

  Future<void> fetchCategories() async {
    if (!mounted) return;
    setState(() {
      isLoadingCategories = true;
      hasCategoriesError = false;
    });

    try {
      final categoriesData = await _categoryService.fetchCategories();
      if (!mounted) return;
      setState(() {
        categories = categoriesData;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        hasCategoriesError = true;
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoadingCategories = false;
        });
      }
    }
  }

  Future<void> fetchProducts({String searchQuery = ""}) async {
    if (!mounted) return;
    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final productsData = await _apiService.searchProducts(
        searchQuery: searchQuery,
        categorySlug: selectedCategorySlug,
        isFeatured: isFeaturedOnly,
        minPrice: minPrice,
        maxPrice: maxPrice,
      );
      if (!mounted) return;
      setState(() {
        products = productsData;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        hasError = true;
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> fetchCategoryProducts(String categorySlug) async {
    if (!mounted) return;
    setState(() {
      isLoading = true;
      hasError = false;
      selectedCategorySlug = categorySlug;
    });

    try {
      final productsData = await _apiService.getCategoryProducts(
        categorySlug: categorySlug,
        isFeatured: isFeaturedOnly,
        minPrice: minPrice,
        maxPrice: maxPrice,
      );
      if (!mounted) return;
      setState(() {
        products = productsData;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        hasError = true;
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void _performSearch() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      final query = _searchController.text;
      fetchProducts(searchQuery: query);
    });
  }

  void _onSearchSubmit(String query) {
    if (query.trim().isEmpty) return;
    if (!recentSearches.contains(query)) {
      setState(() {
        recentSearches.insert(0, query);
      });
    }
    fetchProducts(searchQuery: query);
  }

  bool get isSearchMode =>
      _searchController.text.isNotEmpty ||
      selectedCategorySlug != null ||
      isFeaturedOnly != null ||
      minPrice != null ||
      maxPrice != null;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Image.asset(
          'images/yark_logo.png',
          width: 50,
        ),
        automaticallyImplyLeading:
            selectedCategorySlug != null || widget.popToHomeOnBack,
        leading: (selectedCategorySlug != null || widget.popToHomeOnBack)
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  if (widget.popToHomeOnBack) {
                    Navigator.pop(context);
                  } else {
                    setState(() {
                      selectedCategorySlug = null;
                    });
                    fetchProducts();
                  }
                },
              )
            : null,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: horizontalPadding(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// SEARCH BAR
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _searchController,
                      focusNode: _focusNode,
                      decoration: InputDecoration(
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(
                            color: colorScheme.outline,
                            width: 0.5,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                        hintText: "Search for a product",
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? GestureDetector(
                                onTap: () {
                                  _searchController.clear();
                                  FocusScope.of(context).unfocus();
                                  fetchProducts();
                                },
                                child: const Icon(Icons.close),
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.grey[200],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: _onSearchSubmit,
                    ),
                  ),
                  SizedBox(width: smallSpacing(context)),
                  CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: headerAvatarRadius(context),
                    backgroundImage: const AssetImage('images/profile.png'),
                  ),
                ],
              ),
              SizedBox(height: sectionSpacing(context)),

              if (isLoading || isLoadingCategories)
                const Center(child: CircularProgressIndicator.adaptive())
              else if (hasError || hasCategoriesError)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.cloud_off,
                            size: 48, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          ErrorMessages.loadData,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                )
              else if (!isSearchMode) ...[
                // Categories list
                Text(
                  "All Categories",
                  style: theme.textTheme.headlineLarge,
                ),
                SizedBox(height: sectionSpacing(context)),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return Column(
                      children: [
                        ListTile(
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 8.0),
                          leading: CircleAvatar(
                            backgroundColor: Colors.grey[200],
                            radius: 30,
                            backgroundImage: CachedNetworkImageProvider(
                              normalizeBackendImageUrl(category['image']),
                              headers: apiAssetRequestHeaders(
                                  normalizeBackendImageUrl(category['image'])),
                              errorListener: (error) => Center(
                                child: const Icon(
                                  Icons.broken_image,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            category['name'] ?? 'Unnamed Category',
                            style: theme.textTheme.bodyLarge,
                          ),
                          subtitle: category['description'] != null
                              ? Text(
                                  category['description']!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12),
                                )
                              : null,
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 14,
                            color: Colors.grey,
                          ),
                          onTap: () {
                            fetchCategoryProducts(category['slug']);
                          },
                        ),
                        Divider(color: Colors.grey.shade200),
                      ],
                    );
                  },
                ),
              ] else ...[
                if (products.isEmpty)
                  Column(
                    children: [
                      const SizedBox(height: 40),
                      Center(
                        child: Column(
                          children: [
                            Image.asset(
                              'images/search.png',
                              height: 150,
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'No results found',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                            if (_searchController.text.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'for "${_searchController.text}"',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            const Text(
                              'Please try different filters or search terms.',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '${products.length} found',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: sectionSpacing(context)),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: gridCrossAxisCount(context),
                          childAspectRatio: gridChildAspectRatio(context),
                          crossAxisSpacing: gridCrossAxisSpacing(context),
                          mainAxisSpacing: gridMainAxisSpacing(context),
                        ),
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final productData = products[index];

                          final product = Product.fromJson(productData);
                          return ProductCard(
                            product: product,
                            onFavoriteChanged: () {},
                            popToRootOnBack: widget.popToHomeOnBack,
                          );
                        },
                      ),
                    ],
                  ),
                if (products.isEmpty &&
                    _searchController.text.isEmpty &&
                    selectedCategorySlug == null &&
                    isFeaturedOnly == null &&
                    minPrice == null &&
                    maxPrice == null &&
                    recentSearches.isNotEmpty) ...[
                  SizedBox(height: sectionSpacing(context)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Recent searches",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          setState(() => recentSearches.clear());
                        },
                        icon: const Icon(Iconsax.trash,
                            color: Colors.red, size: 16),
                        label: const Text("Clear All",
                            style: TextStyle(color: Colors.red)),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 0),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ],
                  ),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: recentSearches.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Iconsax.clock),
                        title: Text(recentSearches[index]),
                        trailing: IconButton(
                          icon: const Icon(Icons.close, size: 16),
                          onPressed: () {
                            setState(() => recentSearches.removeAt(index));
                          },
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        onTap: () {
                          _searchController.text = recentSearches[index];
                          _onSearchSubmit(recentSearches[index]);
                        },
                      );
                    },
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
