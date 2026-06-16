import 'package:flutter/material.dart';
import 'package:netyark/api_service/reset_password/change_password_service.dart';
import 'package:netyark/utils/error_messages.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/widgets/text_formfield.dart';

class ChangePassword extends StatefulWidget {
  const ChangePassword({super.key});

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _handleChangePassword() async {
    if (_currentPasswordController.text.isEmpty) {
      showCustomSnackbar(
          context: context,
          type: SnackbarType.error,
          message: 'Please enter your current password.');
      return;
    }
    if (_newPasswordController.text.isEmpty) {
      showCustomSnackbar(
          context: context,
          type: SnackbarType.error,
          message: 'Please enter a new password.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await ChangePasswordService.changePassword(
        oldPassword: _currentPasswordController.text,
        newPassword: _newPasswordController.text,
      );

      if (!mounted) return;

      setState(() => _isLoading = false);

      if (response['success'] == true) {
        showCustomSnackbar(
            context: context,
            type: SnackbarType.success,
            message: response['message']);
        Navigator.pop(context);
      } else {
        showCustomSnackbar(
            context: context,
            type: SnackbarType.error,
            message: ErrorMessages.snackbarFromLooseMap(
              response,
              fallback: 'Could not change password',
            ));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      showCustomSnackbar(
          context: context,
          type: SnackbarType.error,
          message: 'An unexpected error occurred. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Change Password'),
      ),
      body: Padding(
        padding: kPaddingAll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Current Password', style: theme.textTheme.bodyLarge),
            kVerticalSmallSpace,
            AppTextField(
              isPassword: true,
              controller: _currentPasswordController,
              labelText: '',
              keyboardType: TextInputType.visiblePassword,
              textInputAction: TextInputAction.next,
            ),
            kVerticalMedSpace,
            Text('New Password', style: theme.textTheme.bodyLarge),
            kVerticalSmallSpace,
            AppTextField(
              controller: _newPasswordController,
              labelText: '',
              isPassword: true,
              keyboardType: TextInputType.visiblePassword,
              textInputAction: TextInputAction.done,
            ),
            const Spacer(),
            AppButton(
              text: 'Save changes',
              onPressed: _handleChangePassword,
              type: ButtonType.secondary,
              state:
                  _isLoading ? ButtonState.loading : ButtonState.defaultState,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }
}
