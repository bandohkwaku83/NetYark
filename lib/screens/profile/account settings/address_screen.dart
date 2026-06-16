import 'package:flutter/material.dart';
import 'package:netyark/utils/error_messages.dart';
import 'package:netyark/api_service/edit/create_address_service.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/widgets/responsive.dart';
import 'package:netyark/widgets/address/add_address.dart';
import 'package:netyark/widgets/address/edit_adress.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  AddressScreenState createState() => AddressScreenState();
}

class AddressScreenState extends State<AddressScreen> {
  List<Map<String, dynamic>> addresses = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchAddresses();
  }

  void _addAddress({
    required String fullName,
    required String street,
    required String city,
    required String region,
    required String phone,
    required bool isDefault,
  }) {
    setState(() {
      if (isDefault) {
        for (var address in addresses) {
          address['isDefault'] = false;
        }
      }
      addresses.add({
        'full_name': fullName,
        'address': '$street, $city, $region',
        'street': street,
        'city': city,
        'region': region,
        'phone': phone,
        'isDefault': isDefault,
      });
    });
  }

  void _updateAddress({
    required String oldName,
    required String fullName,
    required String street,
    required String city,
    required String region,
    required String phone,
    required bool isDefault,
  }) {
    setState(() {
      if (isDefault) {
        for (var address in addresses) {
          address['isDefault'] = false;
        }
      }
      final index = addresses.indexWhere((a) => a['full_name'] == oldName);
      if (index != -1) {
        addresses[index] = {
          'full_name': fullName,
          'address': '$street, $city, $region',
          'street': street,
          'city': city,
          'region': region,
          'phone': phone,
          'isDefault': isDefault,
        };
      }
    });
  }

  Future<void> _fetchAddresses() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final response = await CreateAddressService.fetchSavedAddresses();

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (response['success'] == true) {
      try {
        final responseData = response['data'] as Map<String, dynamic>;
        final billingAddresses = responseData['billing_addresses'] as List;

        setState(() {
          addresses = billingAddresses.map<Map<String, dynamic>>((address) {
            return {
              'id': address['id'],
              'full_name': address['full_name'] ?? 'No Name',
              'address':
                  '${address['address_line1'] ?? ''}, ${address['city'] ?? ''}, ${address['country'] ?? ''}',
              'street': address['address_line1'] ?? '',
              'city': address['city'] ?? '',
              'region': address['state'] ?? '',
              'country': address['country'] ?? '',
              'phone': address['phone'] ?? '',
              'isDefault': address['is_default'] ?? false,
            };
          }).toList();
        });
      } catch (e) {
        setState(() {
          _errorMessage = ErrorMessages.forSnackBar(e.toString());
        });
        showCustomSnackbar(
            context: context,
            type: SnackbarType.error,
            message: ErrorMessages.snackbarFromLooseMap(
              response,
              fallback: ErrorMessages.tryAgain,
            ));
      }
    } else {
      setState(() {
        _errorMessage = ErrorMessages.snackbarFromLooseMap(
          response,
          fallback: ErrorMessages.tryAgain,
        );
      });
      showCustomSnackbar(
          context: context,
          type: SnackbarType.error,
          message: ErrorMessages.snackbarFromLooseMap(
            response,
            fallback: ErrorMessages.tryAgain,
          ));
    }
  }

  Future<bool> _removeAddress(Map<String, dynamic> address) async {
    if (!mounted) return false;

    setState(() {
      _isLoading = true;
    });

    try {
      final response =
          await CreateAddressService.removeBillingAddress(address['id']);

      if (!mounted) return false;

      if (response['success'] == true) {
        // Remove the address from the local list
        setState(() {
          addresses.removeWhere((a) => a['id'] == address['id']);
        });

        // Show success message
        if (mounted) {
          showCustomSnackbar(
            context: context,
            type: SnackbarType.success,
            message: response['message'] ?? 'Address removed successfully',
          );
        }

        return true;
      } else {
        // Show error from API
        if (mounted) {
          showCustomSnackbar(
            context: context,
            type: SnackbarType.error,
            message: ErrorMessages.snackbarFromLooseMap(
              response,
              fallback: ErrorMessages.tryAgain,
            ),
          );
        }
        return false;
      }
    } catch (e) {
      // Show general error
      if (mounted) {
        showCustomSnackbar(
          context: context,
          type: SnackbarType.error,
          message: ErrorMessages.forSnackBar(e.toString()),
        );
      }
      return false;
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back),
          style: IconButton.styleFrom(
            shape: CircleBorder(
              side: BorderSide(width: 0.2),
            ),
          ),
        ),
        title: Text('Address'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator.adaptive())
          : addresses.isEmpty
              ? _buildEmptyState(context)
              : Padding(
                  padding: EdgeInsets.all(defaultPadding(context)),
                  child: Column(
                    children: [
                      if (_errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Text(
                            ErrorMessages.forSnackBar(_errorMessage),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.error,
                            ),
                          ),
                        ),
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: _fetchAddresses,
                          child: ListView.builder(
                            itemCount: addresses.length,
                            itemBuilder: (context, index) {
                              final address = addresses[index];
                              return Column(
                                children: [
                                  _buildAddressItem(
                                    context,
                                    address['full_name'],
                                    address['address'],
                                    address['isDefault'],
                                    address,
                                  ),
                                  kVerticalMedSpace,
                                  kDivider,
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                      AppButton(
                        type: ButtonType.secondary,
                        text: 'Add new Address',
                        onPressed: () => showAddAddressBottomSheet(context),
                      ),
                      kVerticalDoubleSpace,
                    ],
                  ),
                ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'images/location.png',
              height: 150,
            ),
            SizedBox(height: 24),
            Text(
              'No saved address yet',
              style: theme.textTheme.titleMedium!.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            GestureDetector(
              onTap: () => showAddAddressBottomSheet(context),
              child: Text(
                'Add your first address now',
                style: theme.textTheme.bodyLarge!.copyWith(
                  color: colorScheme.primary,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressItem(
    BuildContext context,
    String fullName,
    String address,
    bool isDefault,
    Map<String, dynamic> fullAddress,
  ) {
    final theme = Theme.of(context);

    return Padding(
      padding: horizontalPadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                fullName,
                style: theme.textTheme.titleMedium,
              ),
              if (isDefault)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Color(0xFF176448),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Text(
                    'Default',
                    style: theme.textTheme.bodyMedium!
                        .copyWith(color: Colors.white),
                  ),
                ),
            ],
          ),
          SizedBox(height: 5),
          Text(
            address,
            style: theme.textTheme.bodyLarge,
          ),
          SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => showEditBottomSheet(context, fullAddress),
                child: Text(
                  'Edit',
                  style: theme.textTheme.bodyLarge!.copyWith(
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              kHorizontalMedSpace,
              kHorizontalSmallSpace,
              GestureDetector(
                onTap: () async {
                  final confirm = await showConfirmationBottomSheet(
                    context: context,
                    title: 'Remove Address?',
                    message:
                        'Are you sure you want to remove this address from your account?',
                    buttonText: 'Remove',
                    onPressed: () {},
                  );
                  if (confirm == true) {
                    final success = await _removeAddress(fullAddress);
                    if (success && mounted) {}
                  }
                },
                child: Text(
                  'Remove',
                  style: theme.textTheme.bodyLarge!.copyWith(
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> showEditBottomSheet(
      BuildContext context, Map<String, dynamic> address) async {
    await showModalBottomSheet(
      isScrollControlled: true,
      enableDrag: true,
      showDragHandle: true,
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => EditAddressBottomSheet(
        parentContext: context,
        address: address,
        onAddressUpdated: _updateAddress,
      ),
    );
  }

  Future<void> showAddAddressBottomSheet(BuildContext context) async {
    await showModalBottomSheet(
      isScrollControlled: true,
      enableDrag: true,
      showDragHandle: true,
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => AddAddressBottomSheet(
        parentContext: context,
        onAddressAdded: _addAddress,
      ),
    );
  }

  Future<bool?> showConfirmationBottomSheet({
    required BuildContext context,
    required String title,
    required String message,
    required String buttonText,
    required Function() onPressed,
  }) async {
    return await showModalBottomSheet<bool>(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        bool isLoading = false;
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleLarge),
                  SizedBox(height: 8),
                  Text(message, style: Theme.of(context).textTheme.bodyLarge),
                  SizedBox(height: 16),
                  AppButton(
                    text: buttonText,
                    type: ButtonType.secondary,
                    state: isLoading
                        ? ButtonState.loading
                        : ButtonState.defaultState,
                    onPressed: () async {
                      setModalState(() => isLoading = true);
                      try {
                        await onPressed();
                        if (mounted) Navigator.pop(context, true);
                      } catch (e) {
                        if (mounted) Navigator.pop(context, false);

                        showCustomSnackbar(
                            context: context,
                            type: SnackbarType.error,
                            message: 'An error occured');
                      }
                    },
                  ),
                  SizedBox(height: 8),
                  if (!isLoading)
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text('Cancel'),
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
