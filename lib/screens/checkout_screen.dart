import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:netyark/api_service/checkout_service.dart';
import 'package:netyark/api_service/edit/create_address_service.dart';
import 'package:netyark/api_service/payment_callback.dart';
import 'package:netyark/api_service/place_order_service.dart';
import 'package:netyark/api_service/token.dart';
import 'package:netyark/utils/auth_utils.dart';
import 'package:netyark/utils/error_messages.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/widgets/responsive.dart';
import 'package:netyark/widgets/main_screen.dart';
import 'package:netyark/model/checkout_model.dart';
import 'package:netyark/screens/landing_page/sign_in.dart';
import 'package:netyark/screens/order_confirmation.dart';
import 'package:netyark/widgets/scaffold_with_navbar.dart';
import 'package:netyark/widgets/text_formfield.dart';
import 'package:netyark/widgets/webview.dart';
import 'dart:async';
import 'dart:developer' as developer;

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _isLoading = true;
  bool _placeOrderBusy = false;
  String? _errorMessage;
  CheckoutData? _checkoutData;
  int _selectedAddressIndex = -1;
  int? _selectedDeliveryMethodId;
  double _deliveryCost = 0.0;
  bool _isDeliverySelected = false;
  int? _selectedPaymentMethodId;
  bool _isLoggedIn = false;
  int? _selectedStoreId;

  @override
  void initState() {
    super.initState();
    _loadCheckout();
  }

  Future<void> _loadCheckout() async {
    if (!await AuthUtils.isLoggedIn) {
      if (mounted) {
        setState(() {
          _isLoggedIn = false;
          _isLoading = false;
          _errorMessage = 'Please sign in to checkout';
        });
      }
      return;
    }
    setState(() => _isLoggedIn = true);
    _fetchCheckoutData();
  }

  Future<void> _fetchCheckoutData() async {
    try {
      final apiService = CheckoutService();
      final data = await apiService.fetchCheckoutData();
      setState(() {
        _checkoutData = CheckoutData.fromJson(data['data']);
        _isLoading = false;
        if (_checkoutData!.paymentMethods.isNotEmpty) {
          _selectedPaymentMethodId = _checkoutData!.paymentMethods[0].id;
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = ErrorMessages.forSnackBar(e.toString());
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AppScaffoldWithNav(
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
        title: const Text('Checkout'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator.adaptive())
          : _errorMessage != null
              ? _buildErrorBody(theme)
              : _checkoutData == null
                  ? const Center(child: Text('No checkout data available'))
                  : Column(
                      children: [
                        Expanded(
                          child: ListView(
                            padding: const EdgeInsets.all(16),
                            children: [
                              if (!_isLoggedIn)
                                _buildSectionTile(
                                  title: 'Sign in or Create account',
                                  subtitle:
                                      'Please sign in or create an account',
                                  onTap: () async {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) => const LoginScreen()),
                                    );
                                    if (result == true) {
                                      _loadCheckout();
                                    }
                                  },
                                ),
                              // _buildCartItemsSection(theme, colorScheme),
                              //  kDivider,
                              _buildSectionTile(
                                title: 'Delivery information',
                                subtitle: _selectedAddressIndex >= 0 &&
                                        _selectedAddressIndex <
                                            _checkoutData!
                                                .billingAddresses.length
                                    ? _formatAddress(
                                        _checkoutData!.billingAddresses[
                                            _selectedAddressIndex],
                                      )
                                    : 'Please enter your address',
                                trailingText:
                                    _checkoutData!.billingAddresses.isNotEmpty
                                        ? 'Edit'
                                        : 'Add',
                                onTap: () => _showSelectAddressModal(context),
                              ),
                              kDivider,
                              _buildDeliveryMethodSection(theme, colorScheme),
                              kDivider,
                              _buildPaymentMethodSection(theme, colorScheme),
                              kDivider,
                              _buildOrderSummary(theme),
                              kDivider,
                              _buildSectionTile(
                                title: 'Having issues?',
                                subtitle: 'Reach us on phone or WhatsApp',
                                onTap: () {},
                              ),
                            ],
                          ),
                        ),
                        _buildPlaceOrderButton(),
                      ],
                    ),
    );
  }

  String _formatAddress(BillingAddress address) {
    return '${address.fullName},\n${address.addressLine1}${address.addressLine2 != null ? ', ${address.addressLine2}' : ''} ${address.city}, ${address.country},\n${address.phone}';
  }

  Widget _buildErrorBody(ThemeData theme) {
    final isAuthError = AuthUtils.isAuthError(_errorMessage) ||
        (_errorMessage?.toLowerCase().contains('sign in') ?? false);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              ErrorMessages.forSnackBar(_errorMessage),
              textAlign: TextAlign.center,
            ),
            if (isAuthError) ...[
              const SizedBox(height: 16),
              TextButton(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LoginScreen(),
                    ),
                  );
                  if (mounted) _loadCheckout();
                },
                child: const Text('Sign in'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTile({
    required String title,
    required String subtitle,
    String? trailingText,
    required GestureTapCallback? onTap,
  }) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: onTap,
      dense: true,
      title: Text(title, style: theme.textTheme.titleMedium),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodyLarge!.copyWith(color: Colors.grey),
        overflow: TextOverflow.ellipsis,
        maxLines: 2,
      ),
      trailing: trailingText != null
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  trailingText,
                  style:
                      theme.textTheme.bodyLarge!.copyWith(color: Colors.grey),
                ),
                const Icon(Icons.chevron_right),
              ],
            )
          : const Icon(Icons.chevron_right),
    );
  }

  Widget _buildDeliveryMethodSection(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Delivery method', style: theme.textTheme.titleMedium),
        Text(
          'Select delivery method',
          style: theme.textTheme.bodyLarge!.copyWith(color: Colors.grey),
        ),
        const SizedBox(height: 8),
        Column(
          children: _checkoutData!.deliveryMethods.map((method) {
            final isSelected = _selectedDeliveryMethodId == method.id;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedDeliveryMethodId = method.id;
                  _deliveryCost = double.parse(method.cost);
                  _isDeliverySelected = method.name != 'In-store Pickup';
                  if (!_isDeliverySelected &&
                      _checkoutData!.stores.isNotEmpty) {
                    _selectedStoreId = _checkoutData!.stores[0].id;
                  } else {
                    _selectedStoreId = null;
                  }
                });
              },
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: EdgeInsets.all(defaultPadding(context)),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isSelected ? colorScheme.primary : Colors.grey[300]!,
                    width: 2,
                  ),
                  borderRadius: kBorderMediumRadius,
                  color: isSelected ? const Color(0xFFFAFFF6) : Colors.white,
                ),
                child: Row(
                  children: [
                    Icon(
                      method.name == 'In-store Pickup'
                          ? Iconsax.shop
                          : Icons.delivery_dining_outlined,
                      color: isSelected ? colorScheme.primary : Colors.grey,
                      size: 40,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            method.name,
                            style: theme.textTheme.titleMedium!.copyWith(
                              color: isSelected
                                  ? colorScheme.primary
                                  : Colors.black,
                            ),
                          ),
                          Text(
                            method.name == 'In-store Pickup'
                                ? 'Pickup from store (FREE)'
                                : 'GHS ${method.cost} - ${method.deliveryTimeInDays} day${method.deliveryTimeInDays > 1 ? 's' : ''} delivery',
                            style: theme.textTheme.bodyMedium!.copyWith(
                              color: isSelected
                                  ? colorScheme.primary
                                  : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      isSelected
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: isSelected ? colorScheme.primary : Colors.grey,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        if (_isDeliverySelected)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Estimated delivery', style: theme.textTheme.titleMedium),
              Text(
                'Expect your order in ${_checkoutData!.deliveryMethods.firstWhere((m) => m.id == _selectedDeliveryMethodId).deliveryTimeInDays} days',
                style: theme.textTheme.bodyLarge!.copyWith(color: Colors.grey),
              ),
            ],
          )
        else
          _buildStoreLocation(theme, colorScheme),
      ],
    );
  }

  Widget _buildStoreLocation(ThemeData theme, ColorScheme colorScheme) {
    final store =
        _checkoutData!.stores.isNotEmpty ? _checkoutData!.stores[0] : null;
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Store Locations', style: theme.textTheme.titleMedium),
          kVerticalSmallSpace,
          Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFAFFF6),
                border: Border.all(color: Colors.green),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${store?.name ?? 'Store'} ',
                      style: theme.textTheme.titleMedium!
                          .copyWith(color: colorScheme.primary),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      store?.address ?? 'Store Address',
                      style: theme.textTheme.bodyLarge!
                          .copyWith(color: colorScheme.primary),
                    ),
                    Text(
                      store?.phoneNumber ?? 'Store Phone',
                      style: theme.textTheme.bodyLarge!
                          .copyWith(color: colorScheme.primary),
                    ),
                    Text(
                      '${store?.city ?? 'City'}, ${store?.country ?? 'Country'}',
                      style: theme.textTheme.bodyLarge!
                          .copyWith(color: colorScheme.primary),
                    ),
                    const SizedBox(height: 4),
                  ]))
        ]));
  }

  Widget _buildPaymentMethodSection(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Payment information', style: theme.textTheme.titleMedium),
        Text(
          'Select payment method',
          style: theme.textTheme.bodyLarge!.copyWith(color: Colors.grey),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            // if (_checkoutData!.paymentMethods.isNotEmpty)
            //   _buildDeliveryOption(
            //     icon: Iconsax.money,
            //     label: 'Cash on delivery',
            //     selected: _selectedPaymentMethodId == 1,
            //     onTap: () {
            //       setState(() => _selectedPaymentMethodId = 1);
            //     },
            //   ),
            // const SizedBox(width: 12),
            if (_checkoutData!.paymentMethods.length > 1)
              _buildDeliveryOption(
                icon: Iconsax.mobile,
                label: 'Online payment',
                selected: _selectedPaymentMethodId == 2,
                onTap: () {
                  setState(() => _selectedPaymentMethodId = 2);
                },
              )
            else
              _buildDeliveryOption(
                icon: Iconsax.mobile,
                label: 'No payment method',
                selected: false,
                onTap: () {},
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildDeliveryOption({
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(defaultPadding(context)),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? colorScheme.primary : Colors.grey[300]!,
              width: 2,
            ),
            borderRadius: kBorderMediumRadius,
            color: selected ? const Color(0xFFFAFFF6) : Colors.white,
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: selected ? colorScheme.primary : Colors.grey,
                size: 40,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: theme.textTheme.titleMedium!.copyWith(
                  color: selected ? colorScheme.primary : Colors.black,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderSummary(ThemeData theme) {
    final subtotal = _checkoutData!.totalAmount;
    final total = subtotal + (_isDeliverySelected ? _deliveryCost : 0.0);

    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text('Order summary', style: theme.textTheme.titleMedium),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ..._checkoutData!.cartItems.map((item) {
                final product = item.product;
                final variant = item.variant;

                final variantText =
                    (variant != null && variant.attributes.isNotEmpty)
                        ? variant.attributes[0].value
                        : '';

                final itemPrice =
                    (variant != null ? variant.price : product.price) *
                        item.quantity;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${item.quantity}x ${product.name}${variantText.isNotEmpty ? ' ($variantText)' : ''}',
                          style: theme.textTheme.bodyLarge!
                              .copyWith(color: Colors.grey),
                        ),
                      ),
                      Text(
                        'GHS ${itemPrice.toStringAsFixed(2)}',
                        style: theme.textTheme.bodyLarge!
                            .copyWith(color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Subtotal:',
                    style:
                        theme.textTheme.bodyLarge!.copyWith(color: Colors.grey),
                  ),
                  Text(
                    'GHS ${subtotal.toStringAsFixed(2)}',
                    style:
                        theme.textTheme.bodyLarge!.copyWith(color: Colors.grey),
                  ),
                ],
              ),
              if (_isDeliverySelected)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Delivery:',
                      style: theme.textTheme.bodyLarge!
                          .copyWith(color: Colors.grey),
                    ),
                    Text(
                      'GHS ${_deliveryCost.toStringAsFixed(2)}',
                      style: theme.textTheme.bodyLarge!
                          .copyWith(color: Colors.grey),
                    ),
                  ],
                ),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total:',
                    style: theme.textTheme.bodyLarge!.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'GHS ${total.toStringAsFixed(2)}',
                    style: theme.textTheme.bodyLarge!.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceOrderButton() {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: AppButton(
        text: 'Place Order',
        state: _placeOrderBusy ? ButtonState.loading : ButtonState.defaultState,
        onPressed: () => _handlePlaceOrder(),
      ),
    );
  }

  Future<void> _handlePlaceOrder() async {
    // Validation checks
    if (_selectedAddressIndex < 0 ||
        _selectedAddressIndex >= _checkoutData!.billingAddresses.length) {
      showCustomSnackbar(
          context: context,
          type: SnackbarType.error,
          message: 'Please select a billing address.');
      return;
    }
    if (_selectedDeliveryMethodId == null) {
      showCustomSnackbar(
          context: context,
          type: SnackbarType.error,
          message: 'Please select a delivery method.');
      return;
    }
    if (_selectedPaymentMethodId == null) {
      showCustomSnackbar(
          context: context,
          type: SnackbarType.error,
          message: 'Please select a payment method.');
      return;
    }
    if (!_isDeliverySelected && _selectedStoreId == null) {
      showCustomSnackbar(
          context: context,
          type: SnackbarType.error,
          message: 'Please select a store for in-store pickup.');
      return;
    }

    setState(() => _placeOrderBusy = true);

    try {
      final placeOrderService = PlaceOrderService();
      final selectedAddress =
          _checkoutData!.billingAddresses[_selectedAddressIndex];
      final actualBillingAddressId = selectedAddress.id;

      final result = await placeOrderService.placeOrder(
        billingAddressId: actualBillingAddressId,
        deliveryMethodId: _selectedDeliveryMethodId!,
        paymentMethodId: _selectedPaymentMethodId!,
        storeId: _selectedStoreId,
      );

      if (result.isEmpty) {
        throw Exception('Empty response from server');
      }

      final bool isSuccess = result['success'] == true;

      if (isSuccess) {
        final orderData = result['data'];
        if (_selectedPaymentMethodId == 1) {
          await _navigateToOrderConfirmation(orderData ?? {});
        } else if (_selectedPaymentMethodId == 2) {
          await _handleOnlinePayment(orderData);
        } else {
          throw Exception('Invalid payment method selected');
        }
      } else {
        final errorMessage =
            result['message'] as String? ?? 'Order placement failed';
        throw Exception(errorMessage);
      }
    } catch (e) {
      if (kDebugMode) {
        developer.log('Error placing order: $e', name: 'CheckoutScreen');
      }
      showCustomSnackbar(
          context: context,
          type: SnackbarType.error,
          message: ErrorMessages.forSnackBar(e.toString()));
    } finally {
      if (mounted) {
        setState(() => _placeOrderBusy = false);
      }
    }
  }

  Future<void> _navigateToOrderConfirmation(
      Map<String, dynamic> orderData) async {
    if (!mounted) return;

    await Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => OrderConfirmationScreen(
          orderData: orderData,
        ),
      ),
    );
  }

  Future<void> _handleOnlinePayment(dynamic orderData) async {
    if (orderData == null) {
      throw Exception('No payment data received from server');
    }

    // Handle nested data structure safely
    Map<String, dynamic>? paymentData;

    if (orderData is Map<String, dynamic>) {
      paymentData = orderData['data'] as Map<String, dynamic>?;
    }

    if (paymentData == null) {
      throw Exception('Invalid payment data structure');
    }

    final checkoutUrl = paymentData['checkout_url'] as String?;
    final reference = paymentData['reference'] as String?;

    if (checkoutUrl == null || checkoutUrl.isEmpty) {
      throw Exception('Payment URL not provided by server');
    }

    if (reference == null || reference.isEmpty) {
      throw Exception('Payment reference not provided by server');
    }

    await _openPaymentInApp(checkoutUrl, reference, orderData);
  }

  Future<void> _openPaymentInApp(
      String url, String reference, Map<String, dynamic> orderData) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentWebViewScreen(
          paymentUrl: url,
          reference: reference,
          orderData: orderData,
          onPaymentComplete: (ref, orderData) async {
            // This will be called when payment is complete
            await _handlePaymentReturn(ref);
          },
          onPaymentCancel: () {
            Navigator.pop(context);
            showCustomSnackbar(
              type: SnackbarType.error,
              context: context,
              message: 'Payment cancelled',
            );
          },
        ),
      ),
    );
  }

  Future<void> _handlePaymentReturn(String reference) async {
    if (!mounted) return;

    try {
      setState(() => _isLoading = true);

      // Add a small delay to ensure payment is fully processed
      await Future.delayed(const Duration(seconds: 1));

      final paymentService = PaymentCallbackService();
      final paymentResult = await paymentService.processPaymentCompletion(
        checkoutId: reference,
        reference: reference,
        webhookId: reference,
      );

      if (!mounted) return;

      setState(() => _isLoading = false);

      if (paymentResult['success'] == true) {
        final orderData = paymentResult['data'] as Map<String, dynamic>? ?? {};

        // Clear the entire navigation stack and go to confirmation
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => OrderConfirmationScreen(
              orderData: orderData,
            ),
          ),
          (route) => false, // Remove all previous routes
        );
      } else {
        showCustomSnackbar(
            context: context,
            type: SnackbarType.error,
            message: ErrorMessages.snackbarFromLooseMap(
              paymentResult,
              fallback: 'Payment verification failed.',
            ));
        // Optionally navigate back to cart if verification fails
        Navigator.pop(context);
      }
    } catch (e) {
      if (kDebugMode) {
        developer.log('Error handling payment return: $e',
            name: 'CheckoutScreen');
      }

      if (mounted) {
        setState(() => _isLoading = false);
        showCustomSnackbar(
            context: context,
            type: SnackbarType.error,
            message:
                'Error verifying payment. Please check your order status.');
        Navigator.pop(context);
      }
    }
  }

  void _showSelectAddressModal(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 5,
                    width: 40,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Select Address',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ..._checkoutData!.billingAddresses
                      .asMap()
                      .entries
                      .map((entry) {
                    final index = entry.key;
                    final address = entry.value;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: _selectedAddressIndex == index
                              ? colorScheme.primary
                              : Colors.grey.shade300,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        leading: Radio<int>(
                          value: index,
                          groupValue: _selectedAddressIndex,
                          activeColor: colorScheme.primary,
                          onChanged: (value) {
                            setModalState(() => _selectedAddressIndex = value!);
                            setState(() => _selectedAddressIndex = value!);
                          },
                        ),
                        title: Text(
                          address.fullName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${address.addressLine1}${address.addressLine2 != null ? ', ${address.addressLine2}' : ''}, ${address.city}, ${address.country}',
                        ),
                        trailing: Text(
                          'Edit',
                          style: theme.textTheme.bodyLarge!.copyWith(
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        onTap: () {
                          setModalState(() => _selectedAddressIndex = index);
                          setState(() => _selectedAddressIndex = index);
                        },
                      ),
                    );
                  }),
                  AppButton(
                    text: 'Add New Address',
                    type: ButtonType.outline,
                    onPressed: () => _showAddAddressBottomSheet(context),
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    text: 'Continue',
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showAddAddressBottomSheet(BuildContext context) async {
    final nameController = TextEditingController();
    final streetController = TextEditingController();
    final cityController = TextEditingController();
    final regionController = TextEditingController();
    final phoneController = TextEditingController();
    bool isDefault = false;

    final theme = Theme.of(context);
    await showModalBottomSheet(
      backgroundColor: Theme.of(context).colorScheme.surface,
      isScrollControlled: true,
      enableDrag: true,
      showDragHandle: true,
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        var savingCheckoutAddress = false;
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Add New Address',
                        style: theme.textTheme.titleLarge,
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Text(
                          'Cancel',
                          style: theme.textTheme.bodyLarge!.copyWith(
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                  kVerticalMedSpace,
                  Text('Full name', style: theme.textTheme.bodyLarge),
                  kVerticalSmallSpace,
                  AppTextField(
                    labelText: 'Enter full name',
                    controller: nameController,
                  ),
                  kVerticalMedSpace,
                  Text('Street address', style: theme.textTheme.bodyLarge),
                  kVerticalSmallSpace,
                  AppTextField(
                    labelText: 'Enter street address',
                    controller: streetController,
                  ),
                  kVerticalMedSpace,
                  Text('Town/City', style: theme.textTheme.bodyLarge),
                  kVerticalSmallSpace,
                  AppTextField(
                    labelText: 'Enter town/city',
                    controller: cityController,
                  ),
                  kVerticalMedSpace,
                  Text('Region', style: theme.textTheme.bodyLarge),
                  kVerticalSmallSpace,
                  AppTextField(
                    labelText: 'Enter region',
                    controller: regionController,
                  ),
                  kVerticalMedSpace,
                  Text('Phone', style: theme.textTheme.bodyLarge),
                  kVerticalSmallSpace,
                  AppTextField(
                    labelText: 'Enter phone number',
                    controller: phoneController,
                  ),
                  kVerticalMedSpace,
                  Row(
                    children: [
                      Checkbox(
                        fillColor: WidgetStateProperty.all(Colors.black),
                        value: isDefault,
                        onChanged: (value) {
                          setModalState(() {
                            isDefault = value ?? false;
                          });
                        },
                      ),
                      const Text('Set as my default address'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  AppButton(
                    text: 'Save',
                    type: ButtonType.secondary,
                    state: savingCheckoutAddress
                        ? ButtonState.loading
                        : ButtonState.defaultState,
                    onPressed: () async {
                      if (nameController.text.isEmpty ||
                          streetController.text.isEmpty ||
                          cityController.text.isEmpty ||
                          regionController.text.isEmpty ||
                          phoneController.text.isEmpty) {
                        showCustomSnackbar(
                          context: context,
                          type: SnackbarType.error,
                          message: 'Please fill all required fields',
                        );
                        return;
                      }

                      setModalState(() => savingCheckoutAddress = true);
                      final apiService = CreateAddressService();
                      final response =
                          await apiService.editOrCreateBillingAddress(
                        fullName: nameController.text,
                        addressLine1: streetController.text,
                        addressLine2: null,
                        city: cityController.text,
                        country: regionController.text,
                        phone: phoneController.text,
                        isDefault: isDefault,
                      );

                      if (response['success']) {
                        Navigator.of(context).pop();
                        Navigator.of(context).pop();
                        await _fetchCheckoutData();

                        if (_checkoutData != null &&
                            _checkoutData!.billingAddresses.isNotEmpty) {
                          setState(() {
                            _selectedAddressIndex =
                                _checkoutData!.billingAddresses.length - 1;
                          });
                        }

                        if (mounted) {
                          Future.microtask(() {
                            showCustomSnackbar(
                              context: context,
                              type: SnackbarType.success,
                              message: response['data']?['message'] ??
                                  'Address added successfully',
                            );
                          });
                        }
                      } else {
                        setModalState(() => savingCheckoutAddress = false);
                        showCustomSnackbar(
                          context: context,
                          type: SnackbarType.error,
                          message: ErrorMessages.snackbarFromLooseMap(
                            response,
                            fallback: 'Failed to add address',
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
