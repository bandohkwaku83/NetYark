import 'package:flutter/material.dart';
import 'package:netyark/api_service/token.dart';
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/widgets/main_screen.dart';
import 'package:netyark/screens/profile/order_history.dart';
import 'package:netyark/widgets/scaffold_with_navbar.dart';

class OrderConfirmationScreen extends StatelessWidget {
  final Map<String, dynamic> orderData;

  const OrderConfirmationScreen({
    super.key,
    required this.orderData,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    // Extract order details from the orderData
    final orderNumber = orderData['order_number'] ?? 'NM4712';
    final totalAmount = orderData['total_amount'] != null
        ? 'Ghc${orderData['total_amount'].toStringAsFixed(2)}'
        : '';
    final deliveryMethod = orderData['delivery_method'] ?? 'Standard Delivery';

    return PopScope(
      canPop: false,
      child: AppScaffoldWithNav(
        currentIndex: 3,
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
          automaticallyImplyLeading: false,
          // leading: IconButton(
          //   onPressed: () {
          //     Navigator.pop(context);
          //   },
          //   icon: const Icon(Icons.arrow_back),
          //   style: IconButton.styleFrom(
          //     shape: CircleBorder(
          //       side: BorderSide(
          //         width: 0.2,
          //       ),
          //     ),
          //   ),
          // ),
          title: const Text('Order confirmation'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              /// Success Icon - You can replace with your image asset
              Image.asset('images/confirmation.png', height: 200),
              const SizedBox(height: 24),

              Text(
                'Thank you\nfor your order!',
                style: theme.textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                  color: colorScheme.primary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),

              /// Order Info with dynamic data
              Text(
                'Your order #$orderNumber is confirmed\nand is being processed for $deliveryMethod',
                style: TextStyle(color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 8),

              if (totalAmount.isNotEmpty)
                Text(
                  'Total: $totalAmount',
                  style: theme.textTheme.titleMedium,
                ),

              const SizedBox(height: 4),

              // Text(
              //   'Estimated delivery: $estimatedDelivery',
              //   style: TextStyle(color: Colors.grey.shade600),
              // ),
            ],
          ),
        ),

        /// Buttons at Bottom
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppButton(
                text: 'Order details',
                type: ButtonType.outline,
                onPressed: () {
                  Navigator.push(context,
                      MaterialPageRoute(builder: (_) => OrderHistoryScreen()));
                },
              ),
              const SizedBox(height: 12),
              AppButton(
                text: 'Continue shopping',
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MainNavigationWrapper(
                        startIndex: 0,
                        isGuest: AuthService.isGuestMode,
                      ),
                    ),
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
