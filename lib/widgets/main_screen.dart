import 'package:flutter/material.dart';
import 'package:netyark/api_service/token.dart';
import 'package:netyark/screens/homescreen.dart' as homescreen;
import 'package:netyark/screens/landing_page/sign_in.dart';
import 'package:netyark/screens/browse_screen.dart';
import 'package:netyark/screens/cart_screen.dart';
import 'package:netyark/screens/wislist.dart';
import 'package:netyark/screens/profile/profile.dart';
import 'package:netyark/widgets/scaffold_with_navbar.dart';

class MainNavigationWrapper extends StatefulWidget {
  final bool isGuest;
  final int startIndex;
  const MainNavigationWrapper(
      {super.key, required this.startIndex, this.isGuest = false});

  @override
  State<MainNavigationWrapper> createState() => _MainNavigationWrapperState();
}

class _MainNavigationWrapperState extends State<MainNavigationWrapper>
    with WidgetsBindingObserver {
  int _currentIndex = 0;
  bool _isLoading = true;
  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.startIndex;
    WidgetsBinding.instance.addObserver(this);
    _checkAuthStatus();
    _screens = _buildScreens();
  }

  @override
  void didUpdateWidget(MainNavigationWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isGuest != widget.isGuest ||
        oldWidget.startIndex != widget.startIndex) {
      _screens = _buildScreens();
    }
  }

  List<Widget> _buildScreens() {
    return [
      homescreen.HomeScreen(
        isGuest: widget.isGuest,
        onNavigateToBrowseTab: () {
          if (mounted) setState(() => _currentIndex = 1);
        },
      ),
      const BrowseScreen(),
      const FavoriteProductsPage(),
      const CartScreen(),
      const ProfileScreen(),
    ];
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkAuthStatus();
    }
  }

  bool get _isGuest => widget.isGuest || AuthService.isGuestMode;

  Future<void> _checkAuthStatus() async {
    try {
      final token = await AuthService.getToken();
      if (token == null && mounted && !_isGuest) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator.adaptive()),
      );
    }

    // Ensure we don't go out of bounds
    final safeIndex = _currentIndex.clamp(0, _screens.length - 1);

    return AppScaffoldWithNav(
      currentIndex: safeIndex,
      body: IndexedStack(
        index: safeIndex,
        children: _screens,
      ),
      onTabChange: (index) {
        setState(() => _currentIndex = index.clamp(0, _screens.length - 1));
      },
    );
  }
}
