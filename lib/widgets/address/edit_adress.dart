import 'package:flutter/material.dart';
import 'package:netyark/api_service/edit/create_address_service.dart';
import 'package:netyark/utils/error_messages.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/widgets/text_formfield.dart';

class EditAddressBottomSheet extends StatefulWidget {
  final BuildContext parentContext;
  final Map<String, dynamic> address;
  final Function({
    required String oldName,
    required String fullName,
    required String street,
    required String city,
    required String region,
    required String phone,
    required bool isDefault,
  }) onAddressUpdated;

  const EditAddressBottomSheet({
    super.key,
    required this.parentContext,
    required this.address,
    required this.onAddressUpdated,
  });

  @override
  EditAddressBottomSheetState createState() => EditAddressBottomSheetState();
}

class EditAddressBottomSheetState extends State<EditAddressBottomSheet> {
  late final TextEditingController nameController;
  late final TextEditingController streetController;
  late final TextEditingController cityController;
  late final TextEditingController regionController;
  late final TextEditingController phoneController;
  bool isDefault = false;
  bool _saveBusy = false;
  bool _isMounted = true;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
        text: widget.address['full_name']?.toString() ?? '');
    streetController =
        TextEditingController(text: widget.address['street']?.toString() ?? '');
    cityController =
        TextEditingController(text: widget.address['city']?.toString() ?? '');
    regionController =
        TextEditingController(text: widget.address['region']?.toString() ?? '');
    phoneController =
        TextEditingController(text: widget.address['phone']?.toString() ?? '');
    isDefault = widget.address['isDefault'] ?? false;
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
                  'Edit Address',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: TextStyle(decoration: TextDecoration.underline),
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
              text: 'Save changes',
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
                  final response = await apiService.editOrCreateBillingAddress(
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
                      widget.onAddressUpdated(
                        oldName: widget.address['full_name']?.toString() ?? '',
                        fullName: nameController.text,
                        street: streetController.text,
                        city: cityController.text,
                        region: regionController.text,
                        phone: phoneController.text,
                        isDefault: isDefault,
                      );
                      // Show success message from API data if available
                      final message = response['data']?['message'] ??
                          'Address updated successfully';
                      showCustomSnackbar(
                        context: widget.parentContext,
                        type: SnackbarType.success,
                        message: message,
                      );
                    } else {
                      showCustomSnackbar(
                        context: widget.parentContext,
                        type: SnackbarType.error,
                        message: ErrorMessages.snackbarFromLooseMap(
                          response,
                          fallback: 'Failed to update address',
                        ),
                      );
                    }
                  }
                } finally {
                  if (mounted) setState(() => _saveBusy = false);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
