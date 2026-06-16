import 'package:flutter/material.dart';
import 'package:netyark/api_service/token.dart';
import 'package:iconsax/iconsax.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:netyark/widgets/main_screen.dart';
import 'package:netyark/widgets/scaffold_with_navbar.dart';

class ReviewConfirmationScreen extends StatelessWidget {
  // Sample data for additional items to review
  final List<Map<String, dynamic>> additionalItems = [
    {
      'name': 'Long Adjustable Clothing Rack',
      'price': 'Ghc1,250.00',
      'originalPrice': 'Ghc1,555.85',
      'color': 'Black',
      'quantity': 15,
    },
    {
      'name': 'Long Adjustable Clothing Rack',
      'price': 'Ghc1,250.00',
      'originalPrice': 'Ghc1,555.85',
      'color': 'Black',
      'quantity': 1,
    },
  ];

  ReviewConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AppScaffoldWithNav(
      currentIndex: 4,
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
      appBar: AppBar(
          leading: IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(Icons.arrow_back),
            style: IconButton.styleFrom(
              shape: CircleBorder(
                side: BorderSide(
                  width: 0.2,
                ),
              ),
            ),
          ),
          title: Text('Leave a review')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Color(0xFF589511),
                  child: Icon(
                    Iconsax.tick_circle,
                    color: Colors.white,
                    size: 50,
                  ),
                ),
                kVerticalMedSpace,
                Text(
                  'Thank you for your feedback!',
                  style: theme.textTheme.headlineLarge!
                      .copyWith(fontSize: 24, color: colorScheme.primary),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8),
                Text(
                  'Your feedback means a lot to us and helps improve your shopping experience.',
                  style:
                      theme.textTheme.bodyLarge!.copyWith(color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ]),
              kVerticalMedSpace,
              kDivider,
              Text(
                "We'd love to hear thoughts on these",
                style: theme.textTheme.titleMedium,
              ),
              SizedBox(height: 16),
              ListView.separated(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: additionalItems.length,
                separatorBuilder: (context, index) => kVerticalMedSpace,
                itemBuilder: (context, index) {
                  final item = additionalItems[index];
                  return _buildReviewItem(
                    context,
                    item['name'],
                    item['price'],
                    item['originalPrice'],
                    item['color'],
                    item['quantity'],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper method to build review item
  Widget _buildReviewItem(BuildContext context, String name, String price,
      String originalPrice, String color, int quantity) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        ClipRRect(
          borderRadius: kBorderRadius,
          child: const Icon(
            Iconsax.gallery,
            size: 100,
          ),
        ),
        kHorizontalMedSpace,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: theme.textTheme.titleMedium),
            Row(
              children: [
                Text(price,
                    style: theme.textTheme.bodyLarge!
                        .copyWith(fontWeight: FontWeight.bold)),
                SizedBox(width: 8),
                Text(originalPrice,
                    style: theme.textTheme.bodyLarge!.copyWith(
                      decoration: TextDecoration.lineThrough,
                      color: Colors.grey,
                    )),
              ],
            ),
            kVerticalSpace,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  children: [
                    Text('Color: $color', style: theme.textTheme.bodyLarge),
                    Text('Quantity: $quantity',
                        style: theme.textTheme.bodyLarge),
                  ],
                ),
                kHorizontalMedSpace,
                OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    side: BorderSide(
                      color: colorScheme.onPrimary,
                    ),
                  ),
                  child:
                      Text('Leave a review', style: theme.textTheme.bodyMedium),
                ),
              ],
            )
          ],
        ),
      ],
    );
  }
}
