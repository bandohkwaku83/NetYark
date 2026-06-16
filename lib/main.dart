import 'package:flutter/material.dart';
import 'package:netyark/api_service/base_url.dart';
import 'package:netyark/api_service/token.dart';
import 'package:netyark/api_service/wishlist_service.dart';
import 'package:netyark/screens/landing_page/onboarding/onboarding_screen.dart';
import 'package:netyark/screens/landing_page/onboarding/splash_screen.dart';
import 'package:netyark/screens/product_details/wishlist_provider.dart';
import 'package:netyark/service_1/connectivity_service.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/widgets/main_screen.dart';
import 'package:netyark/widgets/offline_banner.dart';
import 'package:provider/provider.dart';
import 'package:netyark/screens/product_details/cart_providers.dart';
import 'package:netyark/services/app_update/app_update_coordinator.dart';
import 'package:netyark/widgets/app_update_host.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final rootNavigatorKey = GlobalKey<NavigatorState>();
  AppUpdateCoordinator.install(rootNavigatorKey);

  assert(() {
    if (apiKey.isEmpty) {
      debugPrint(
        'NetYark: API_KEY is empty. Rebuild with your key file, e.g. '
        'flutter run --dart-define-from-file=dart_define.json '
        '(Cursor/VS Code: dart.flutterRunAdditionalArgs is set in .vscode/settings.json.)',
      );
    }
    return true;
  }());

  runApp(MyApp(navigatorKey: rootNavigatorKey));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.navigatorKey});

  final GlobalKey<NavigatorState> navigatorKey;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ConnectivityProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(
            create: (_) => WishlistProvider(WishlistService())),
      ],
      child: AppUpdateHost(
        child: MaterialApp(
          navigatorKey: navigatorKey,
          scaffoldMessengerKey: rootScaffoldMessengerKey,
          title: 'Microma',
          scrollBehavior:
              const MaterialScrollBehavior().copyWith(overscroll: false),
          builder: (context, child) =>
              OfflineBanner(child: child ?? const SizedBox.shrink()),
          debugShowCheckedModeBanner: false,
          theme: AppThemeData.lightThemeData,
          themeMode: ThemeMode.light,
          home: FutureBuilder(
            future: AuthService.getToken(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SplashScreen();
              } else {
                return snapshot.hasData && snapshot.data != null
                    ? const MainNavigationWrapper(startIndex: 0)
                    : const OnboardingScreen();
              }
            },
          ),
          onGenerateRoute: (settings) {
            switch (settings.name) {
              case '/home':
                return MaterialPageRoute(
                  builder: (_) => MainNavigationWrapper(startIndex: 0),
                );

              default:
                return MaterialPageRoute(
                  builder: (_) => const SplashScreen(),
                );
            }
          },
        ),
      ),
    );
  }
}
