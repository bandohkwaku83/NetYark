import 'package:flutter/material.dart';
import 'package:netyark/api_service/base_url.dart';
import 'package:netyark/api_service/buy_now.dart';
import 'package:netyark/api_service/checkout_service.dart';
import 'package:netyark/api_service/edit/create_address_service.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:netyark/utils/error_messages.dart';
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/widgets/responsive.dart';
import 'package:netyark/model/checkout_model.dart';
import 'package:netyark/model/product.dart';
import 'package:netyark/screens/order_confirmation.dart';
import 'package:netyark/widgets/text_formfield.dart';
import 'package:netyark/widgets/webview.dart';

class BuyNowBottomSheet extends StatefulWidget {
  final Product product;
  final int quantity;
  final ProductVariant? productVariant; // Changed to nullable

  const BuyNowBottomSheet({
    super.key,
    required this.product,
    required this.quantity,
    required this.productVariant, // Now accepts nullable
  });

  @override
  State<BuyNowBottomSheet> createState() => _BuyNowBottomSheetState();
}

class _BuyNowBottomSheetState extends State<BuyNowBottomSheet> {
  CheckoutData? _checkoutData;
  bool _isLoading = true;
  String? _errorMessage;
  int? _selectedPaymentMethodId;
  int? _selectedDeliveryMethodId;
  int? _selectedAddressId;
  int _selectedAddressIndex = -1;
  bool _buyNowBusy = false;

  @override
  void initState() {
    super.initState();
    _fetchCheckoutData();
  }

  Future<void> _handleBuyNow() async {
    if (_selectedAddressId == null ||
        _selectedDeliveryMethodId == null ||
        _selectedPaymentMethodId == null) {
      showCustomSnackbar(
        context: context,
        type: SnackbarType.error,
        message: 'Please select all required options.',
      );
      return;
    }

    setState(() => _buyNowBusy = true);

    var completedSuccessfully = false;
    try {
      final buyNowService = BuyNowService();

      int? productVariantId = widget.productVariant?.id;

      final result = await buyNowService.placeOrder(
        productId: widget.product.id,
        quantity: widget.quantity,
        productVariantId: productVariantId,
        billingAddressId: _selectedAddressId!,
        deliveryMethodId: _selectedDeliveryMethodId!,
        paymentMethodId: _selectedPaymentMethodId!,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        final orderData = result['data'];
        Navigator.pop(context);

        completedSuccessfully = true;

        if (_selectedPaymentMethodId == 1) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => OrderConfirmationScreen(
                orderData: orderData,
              ),
            ),
          );
        } else {
          await _handleOnlinePayment(orderData);
        }
      } else {
        showCustomSnackbar(
          context: context,
          type: SnackbarType.error,
          message: ErrorMessages.snackbarFromLooseMap(
            result,
            fallback: ErrorMessages.tryAgain,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        showCustomSnackbar(
          context: context,
          type: SnackbarType.error,
          message: ErrorMessages.forSnackBar(e.toString()),
        );
      }
    } finally {
      if (!completedSuccessfully && mounted) {
        setState(() => _buyNowBusy = false);
      }
    }
  }

  Future<void> _handleOnlinePayment(dynamic orderData) async {
    Map<String, dynamic>? paymentData;

    if (orderData is Map<String, dynamic>) {
      paymentData = orderData['data'] as Map<String, dynamic>? ?? orderData;
    }

    if (paymentData == null) {
      throw Exception('Invalid payment data structure');
    }

    final paymentUrl = paymentData['payment_url'] as String? ??
        paymentData['paymentUrl'] as String? ??
        paymentData['checkout_url'] as String?;

    final reference = paymentData['reference'] as String? ??
        paymentData['order_reference'] as String? ??
        paymentData['order_id']?.toString() ??
        paymentData['id']?.toString();

    if (paymentUrl == null || paymentUrl.isEmpty) {
      throw Exception('Payment URL not provided by server');
    }

    if (reference == null || reference.isEmpty) {
      throw Exception('Payment reference not provided by server');
    }

    await _openPaymentInApp(paymentUrl, reference, orderData);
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
          onPaymentComplete: (ref, orderData) {
            Navigator.pop(context);
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => OrderConfirmationScreen(
                  orderData: orderData,
                ),
              ),
            );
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
        if (_checkoutData!.deliveryMethods.isNotEmpty) {
          _selectedDeliveryMethodId = _checkoutData!.deliveryMethods[0].id;
        }
        if (_checkoutData!.billingAddresses.isNotEmpty) {
          _selectedAddressId = _checkoutData!.billingAddresses[0].id;
          _selectedAddressIndex = 0;
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = ErrorMessages.forSnackBar(e.toString());
      });
    }
  }

  void _showPaymentMethodBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Select Payment Method',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ..._checkoutData!.paymentMethods.map(
                  (method) => ListTile(
                    leading: Radio<int>(
                      value: method.id,
                      groupValue: _selectedPaymentMethodId,
                      onChanged: (value) {
                        setState(() {
                          _selectedPaymentMethodId = value;
                        });
                        Navigator.pop(context);
                      },
                    ),
                    title: Text(method.paymentType),
                    onTap: () {
                      setState(() {
                        _selectedPaymentMethodId = method.id;
                      });
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeliveryMethodBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Select Delivery Method',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ..._checkoutData!.deliveryMethods.map(
                  (method) => ListTile(
                    leading: Radio<int>(
                      value: method.id,
                      groupValue: _selectedDeliveryMethodId,
                      onChanged: (value) {
                        setState(() {
                          _selectedDeliveryMethodId = value;
                        });
                        Navigator.pop(context);
                      },
                    ),
                    title: Text(method.name),
                    onTap: () {
                      setState(() {
                        _selectedDeliveryMethodId = method.id;
                      });
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAddressBottomSheet() {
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
                  if (_checkoutData?.billingAddresses.isEmpty ?? true)
                    const Text('No addresses available'),
                  if (_checkoutData?.billingAddresses.isNotEmpty ?? false)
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
                              setModalState(
                                  () => _selectedAddressIndex = value!);
                              setState(() {
                                _selectedAddressIndex = value!;
                                _selectedAddressId = address.id;
                              });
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
                            setState(() {
                              _selectedAddressIndex = index;
                              _selectedAddressId = address.id;
                            });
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
    final colorScheme = theme.colorScheme;
    await showModalBottomSheet(
      backgroundColor: colorScheme.surface,
      isScrollControlled: true,
      enableDrag: true,
      showDragHandle: true,
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        var savingBuyNowAddress = false;
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
              ),
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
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
                      Text('Set as my default address'),
                    ],
                  ),
                  SizedBox(height: 20),
                  AppButton(
                    text: 'Save',
                    type: ButtonType.secondary,
                    state: savingBuyNowAddress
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

                      setModalState(() => savingBuyNowAddress = true);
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
                            _selectedAddressId =
                                _checkoutData!.billingAddresses.last.id;
                          });
                        }
                        final message = response['data']?['message'] ??
                            'Address added successfully';
                        showCustomSnackbar(
                          context: context,
                          type: SnackbarType.success,
                          message: message,
                        );
                      } else {
                        setModalState(() => savingBuyNowAddress = false);
                        final errorMessage =
                            response['error'] ?? 'Failed to add address';
                        showCustomSnackbar(
                          context: context,
                          type: SnackbarType.error,
                          message: errorMessage,
                        );
                      }
                    },
                  ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _getSelectedAddress() {
    if (_checkoutData?.billingAddresses.isEmpty == true) {
      return 'No delivery address available';
    }

    final selectedAddress = _checkoutData!.billingAddresses.firstWhere(
        (address) => address.id == _selectedAddressId,
        orElse: () => _checkoutData!.billingAddresses[0]);

    return '${selectedAddress.fullName}\n${selectedAddress.addressLine1}\n${selectedAddress.phone}';
  }

  String _getSelectedDeliveryMethod() {
    if (_checkoutData?.deliveryMethods.isEmpty == true) {
      return 'Standard Delivery';
    }

    final selectedMethod = _checkoutData!.deliveryMethods.firstWhere(
        (method) => method.id == _selectedDeliveryMethodId,
        orElse: () => _checkoutData!.deliveryMethods[0]);

    return selectedMethod.name;
  }

  String _getSelectedPaymentMethod() {
    if (_checkoutData?.paymentMethods.isEmpty == true) {
      return 'Online payment';
    }

    final selectedMethod = _checkoutData!.paymentMethods.firstWhere(
        (method) => method.id == _selectedPaymentMethodId,
        orElse: () => _checkoutData!.paymentMethods[0]);
    return capitalizeWords(selectedMethod.paymentType);
  }

  String capitalizeWords(String str) {
    return str
        .split(' ')
        .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Calculate display price based on whether we have a variant or not
    double displayPrice;
    double originalPrice;

    if (widget.productVariant != null) {
      // Use variant prices if available
      displayPrice = widget.productVariant!.salePrice > 0
          ? widget.productVariant!.salePrice
          : widget.productVariant!.price;
      originalPrice = widget.productVariant!.price;
    } else {
      // Use product prices if no variant
      displayPrice = widget.product.salePrice > 0
          ? widget.product.salePrice
          : widget.product.price;
      originalPrice = widget.product.price;
    }

    if (_isLoading) {
      return SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator.adaptive()),
      );
    }

    if (_errorMessage != null) {
      return SizedBox(
        height: 200,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cloud_off, size: 40, color: Colors.grey[400]),
                const SizedBox(height: 12),
                Text(
                  ErrorMessages.forSnackBar(_errorMessage),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _fetchCheckoutData,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      child: Padding(
        padding: horizontalPadding(context),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  "Buy Now",
                  style: theme.textTheme.headlineLarge,
                ),
                const Spacer(),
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
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    widget.product.image,
                    headers: apiAssetRequestHeaders(widget.product.image),
                    height: 120,
                    width: 120,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey[200],
                      child: const Center(
                        child: Icon(Icons.broken_image, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.product.name,
                        style: theme.textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            "Ghc${displayPrice.toStringAsFixed(2)}",
                            style: theme.textTheme.bodyLarge,
                          ),
                          if (displayPrice < originalPrice) ...[
                            const SizedBox(width: 8),
                            Text(
                              "Ghc${originalPrice.toStringAsFixed(2)}",
                              style: theme.textTheme.bodyLarge!.copyWith(
                                color: Colors.grey,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Quantity: ${widget.quantity}",
                        style: theme.textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            kVerticalDoubleSpace,
            _buildSectionWithAction(
              context,
              title: 'Delivery Information',
              content: _getSelectedAddress(),
              actionText: '',
              onActionTap: _showAddressBottomSheet,
            ),
            kDivider,
            _buildSectionWithAction(
              context,
              title: 'Delivery method',
              content: _getSelectedDeliveryMethod(),
              actionText: 'Change',
              onActionTap: _showDeliveryMethodBottomSheet,
            ),
            kDivider,
            _buildSectionWithAction(
              context,
              title: 'Payment information',
              content: _getSelectedPaymentMethod(),
              actionText: 'Change',
              onActionTap: _showPaymentMethodBottomSheet,
            ),
            kDivider,
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20.0),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Order total",
                          style: theme.textTheme.bodyLarge,
                        ),
                        Text(
                          "Ghc${(displayPrice * widget.quantity).toStringAsFixed(2)}",
                          style: theme.textTheme.headlineLarge,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: AppButton(
                      onPressed: _handleBuyNow,
                      text: _selectedPaymentMethodId == 1
                          ? "Place Order"
                          : "Proceed to payment",
                      state: _buyNowBusy
                          ? ButtonState.loading
                          : ButtonState.defaultState,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionWithAction(
    BuildContext context, {
    required String title,
    required String content,
    required String actionText,
    VoidCallback? onActionTap,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context)
                    .textTheme
                    .headlineLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                content,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: onActionTap,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(50, 0),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(actionText, style: Theme.of(context).textTheme.bodyLarge),
              const Icon(Icons.arrow_forward_ios, size: 15),
            ],
          ),
        ),
      ],
    );
  }
}
