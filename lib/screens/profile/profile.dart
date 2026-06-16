import 'package:flutter/material.dart';
import 'package:netyark/api_service/logout_service.dart';
import 'package:netyark/api_service/profile_details.dart';
import 'package:netyark/api_service/token.dart';
import 'package:netyark/utils/auth_utils.dart';
import 'package:netyark/utils/error_messages.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:iconsax/iconsax.dart';
import 'package:badges/badges.dart' as badges;
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/screens/landing_page/sign_in.dart';
import 'package:netyark/screens/landing_page/onboarding/onboarding_screen.dart';
import 'package:netyark/screens/profile/account%20settings/account_security.dart';
import 'package:netyark/screens/profile/account%20settings/address_screen.dart';
import 'package:netyark/screens/profile/account%20settings/contact.dart';
import 'package:netyark/screens/profile/edit_profile.dart';
import 'package:netyark/screens/profile/order_history.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _profileData;
  bool _isLoading = true;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkAuthAndFetchProfile();
  }

  Future<void> _checkAuthAndFetchProfile() async {
    if (!await AuthUtils.isLoggedIn) {
      if (mounted) {
        setState(() {
          _isLoggedIn = false;
          _isLoading = false;
        });
      }
      return;
    }

    _fetchProfileData();
  }

  Future<void> _fetchProfileData() async {
    try {
      final response = await ProfileApiService.getProfileData();

      if (!mounted) return;
      if (response['success'] == true) {
        setState(() {
          _profileData = response['data'];
          _isLoading = false;
          _isLoggedIn = true;
        });
      } else {
        setState(() {
          _isLoading = false;
          _isLoggedIn = false;
        });

        if (response['statusCode'] == 401) {
          await AuthService.removeToken();
          if (mounted) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const OnboardingScreen()),
              (route) => false,
            );
          }
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isLoggedIn = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator.adaptive()),
      );
    }

    final customer = _profileData?['customer'] ?? {};
    final packedCount = _profileData?['packed_orders_count'] ?? 0;
    final shippedCount = _profileData?['shipped_orders_count'] ?? 0;
    final deliveredCount = _profileData?['delivered_orders_count'] ?? 0;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: const Text('Profile'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: kPaddingLargeAll,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 30,
                    backgroundImage: AssetImage('images/profile.png'),
                  ),
                  kHorizontalSpace,
                  Expanded(
                    child: _isLoggedIn
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                customer['name'] ?? 'No Name',
                                style: theme.textTheme.titleMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                customer['email'] ?? 'No Email',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          )
                        : GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const LoginScreen(),
                                ),
                              ).then((_) => _checkAuthAndFetchProfile());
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
                  ),
                  if (_isLoggedIn) ...[
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditProfileScreen(),
                          ),
                        ).then((_) => _fetchProfileData());
                      },
                      child: CircleAvatar(
                        backgroundColor: colorScheme.onSecondaryContainer,
                        foregroundColor: colorScheme.surface,
                        child: const Icon(Iconsax.user_edit, size: 20),
                      ),
                    ),
                  ],
                ],
              ),
              kVerticalMedSpace,
              kVerticalSpace,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('My Orders', style: theme.textTheme.titleMedium),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => OrderHistoryScreen(),
                        ),
                      );
                    },
                    child: Row(
                      children: const [
                        Text('View all'),
                        Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ],
              ),
              kVerticalMedSpace,
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.onSecondaryContainer,
                  borderRadius: kBorderMediumRadius,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    OrderStatusWidget(
                      title: "Packed",
                      count: packedCount,
                      icon: Iconsax.box_1,
                    ),
                    OrderStatusWidget(
                      title: "Delivery",
                      count: shippedCount,
                      icon: Iconsax.truck,
                    ),
                    OrderStatusWidget(
                      title: "Completed",
                      count: deliveredCount,
                      icon: Iconsax.tick_circle,
                    ),
                  ],
                ),
              ),
              kVerticalMedSpace,
              Text("Account settings", style: theme.textTheme.titleMedium),
              kVerticalSmallSpace,
              Column(
                children: [
                  AccountOption(
                    title: "Address",
                    icon: Iconsax.location,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => AddressScreen()),
                    ),
                  ),
                  kDivider,
                  AccountOption(
                    title: "Account security",
                    icon: Iconsax.lock,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => AccountSecurityScreen()),
                    ),
                  ),
                  kDivider,
                  AccountOption(
                    title: "Contact Us",
                    icon: Iconsax.call,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ContactUsScreen()),
                    ),
                  ),
                  if (_isLoggedIn) ...[
                    kDivider,
                    GestureDetector(
                      onTap: () async {
                        await showConfirmationBottomSheet(
                          context: context,
                          title: 'Logout?',
                          message: 'Are you sure you want to logout?',
                          buttonText: 'Logout',
                          onPressed: () async {
                            final logoutService = LogoutApiService();
                            final result = await logoutService.logout();

                            if (mounted) {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const OnboardingScreen(),
                                ),
                                (route) => false,
                              );

                              if (result['success'] != true) {
                                showCustomSnackbar(
                                  context: context,
                                  type: SnackbarType.error,
                                  message: ErrorMessages.snackbarFromLooseMap(
                                    result,
                                    fallback: 'Logged out locally.',
                                  ),
                                );
                              }
                            }
                          },
                        );
                      },
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          child: const Icon(Iconsax.logout),
                        ),
                        title: Text(
                          'Logout',
                          style: theme.textTheme.bodyLarge!
                              .copyWith(color: Colors.red),
                        ),
                        trailing: Icon(
                          Icons.chevron_right,
                          color: colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OrderStatusWidget extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;

  const OrderStatusWidget({
    super.key,
    required this.title,
    required this.count,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        badges.Badge(
          badgeContent: Text(
            "$count",
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
          badgeStyle: const badges.BadgeStyle(badgeColor: Colors.red),
          child: Icon(icon, color: Colors.white, size: 30),
        ),
        kVerticalSmallSpace,
        Text(
          title,
          style: theme.textTheme.labelLarge!.copyWith(color: Colors.white),
        ),
      ],
    );
  }
}

class AccountOption extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const AccountOption({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE2D7CF),
          foregroundColor: const Color(0xFF523E2D),
          child: Icon(icon, size: 20),
        ),
        title: Text(title, style: theme.textTheme.bodyLarge),
        trailing: Icon(
          Icons.chevron_right,
          color: colorScheme.onPrimary,
        ),
      ),
    );
  }
}
