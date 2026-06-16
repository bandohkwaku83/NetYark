import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class AppScaffoldWithNav extends StatelessWidget {
  final int currentIndex;
  final Widget body;
  final PreferredSizeWidget? appBar;
  final ValueChanged<int>? onTabChange;
  final Widget? bottomNavigationBar;

  const AppScaffoldWithNav({
    super.key,
    required this.body,
    required this.currentIndex,
    this.appBar,
    this.bottomNavigationBar,
    this.onTabChange,
  });

  bool get _isHomeScreen => currentIndex == 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: appBar,
      // ✅ Only wrap in SafeArea for non-home screens
      body: _isHomeScreen ? body : SafeArea(child: body),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (bottomNavigationBar != null) bottomNavigationBar!,
          BottomNavigationBar(
            currentIndex: currentIndex,
            elevation: 5,
            onTap: onTabChange,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: colorScheme.primary,
            unselectedItemColor: const Color(0xFF929292),
            showSelectedLabels: true,
            showUnselectedLabels: true,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Iconsax.home4),
                activeIcon: Icon(Iconsax.home_15),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Iconsax.category),
                activeIcon: Icon(Iconsax.category5),
                label: 'Browse',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.favorite_outline),
                activeIcon: Icon(Icons.favorite),
                label: 'Wishlist',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.shopping_cart_outlined),
                activeIcon: Icon(Icons.shopping_cart),
                label: 'Cart',
              ),
              BottomNavigationBarItem(
                icon: Icon(Iconsax.user),
                activeIcon: Icon(Iconsax.user4),
                label: 'Profile',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
