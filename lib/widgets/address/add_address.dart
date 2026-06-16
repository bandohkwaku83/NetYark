import 'package:flutter/material.dart';
import 'package:netyark/api_service/edit/create_address_service.dart';
import 'package:netyark/utils/error_messages.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/widgets/text_formfield.dart';

class AddAddressBottomSheet extends StatefulWidget {
  final BuildContext parentContext;
  final Function({
    required String fullName,
    required String street,
    required String city,
    required String region,
    required String phone,
    required bool isDefault,
  }) onAddressAdded;

  const AddAddressBottomSheet({
    super.key,
    required this.parentContext,
    required this.onAddressAdded,
  });

  @override
  AddAddressBottomSheetState createState() => AddAddressBottomSheetState();
}

class AddAddressBottomSheetState extends State<AddAddressBottomSheet> {
  final nameController = TextEditingController();
  final streetController = TextEditingController();
  final cityController = TextEditingController();
  final regionController = TextEditingController();
  final phoneController = TextEditingController();
  bool isDefault = false;
  bool _saveBusy = false;
  bool _isMounted = true;
  List<Map<String, dynamic>> addresses = [];

  @override
  void initState() {
    super.initState();
    _fetchAddresses();
  }

  @override
  void dispose() {
    nameController.dispose();
    streetController.dispose();
    cityController.dispose();
    regionController.dispose();
    phoneController.dispose();
    _isMounted = false;
    super.dispose();
  }

  Future<void> _fetchAddresses() async {
    final response = await CreateAddressService.fetchSavedAddresses();

    if (!mounted) return;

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
        showCustomSnackbar(
            context: context,
            type: SnackbarType.error,
            message: ErrorMessages.snackbarFromLooseMap(
              response,
              fallback: ErrorMessages.tryAgain,
            ));
      }
    } else {
      showCustomSnackbar(
          context: context,
          type: SnackbarType.error,
          message: ErrorMessages.snackbarFromLooseMap(
            response,
            fallback: ErrorMessages.tryAgain,
          ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(16)
          .copyWith(bottom: MediaQuery.of(context).viewInsets.bottom + 16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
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
                  activeColor: Colors.white,
                  value: isDefault,
                  onChanged: (value) {
                    setState(() {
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
                state:
                    _saveBusy ? ButtonState.loading : ButtonState.defaultState,
                onPressed: () async {
                  if (nameController.text.isEmpty ||
                      streetController.text.isEmpty ||
                      cityController.text.isEmpty ||
                      regionController.text.isEmpty ||
                      phoneController.text.isEmpty) {
                    showCustomSnackbar(
                        context: context,
                        type: SnackbarType.error,
                        message: 'Please fill all required fields');

                    return;
                  }

                  setState(() => _saveBusy = true);
                  try {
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

                    if (_isMounted) {
                      Navigator.pop(context);
                      if (response['success']) {
                        widget.onAddressAdded(
                          fullName: nameController.text,
                          street: streetController.text,
                          city: cityController.text,
                          region: regionController.text,
                          phone: phoneController.text,
                          isDefault: isDefault,
                        );
                        _fetchAddresses();

                        final message = response['data']?['message'] ??
                            'Address added successfully';
                        showCustomSnackbar(
                            context: context,
                            type: SnackbarType.success,
                            message: message);
                      } else {
                        showCustomSnackbar(
                            context: context,
                            type: SnackbarType.error,
                            message: ErrorMessages.snackbarFromLooseMap(
                              response,
                              fallback: 'Failed to add address',
                            ),
                        );
                      }
                    }
                  } finally {
                    if (mounted) setState(() => _saveBusy = false);
                  }
                }),
          ],
        ),
      ),
    );
  }
}
