import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:netyark/api_service/reset_password/reset_password_service.dart';
import 'package:netyark/utils/error_messages.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/widgets/responsive.dart';
import 'package:netyark/widgets/main_screen.dart';
import 'package:netyark/widgets/text_formfield.dart';

class CreateNewPassword extends StatefulWidget {
  final String email;
  final String otpCode;

  const CreateNewPassword({
    super.key,
    required this.email,
    required this.otpCode,
  });

  @override
  State<CreateNewPassword> createState() => _CreateNewPasswordState();
}

class _CreateNewPasswordState extends State<CreateNewPassword> {
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool _isPasswordVisible = false;
  bool _isLoading = false;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Image.asset(
          'images/yark_logo.png',
          width: authHeaderLogoWidth(context),
        ),
      ),
      body: SafeArea(
        child: KeyboardFriendlyScrollBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: sectionSpacing(context) + 8),
              Text(
                'Create New Password',
                style: theme.textTheme.headlineLarge!.copyWith(
                  fontSize: authScreenTitleFontSize(context),
                ),
              ),
              SizedBox(height: sectionSpacing(context)),
              Text(
                'Create your new password',
                style: theme.textTheme.bodyLarge,
              ),
              SizedBox(height: sectionSpacing(context)),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Password', style: theme.textTheme.bodyLarge),
                  kVerticalSmallSpace,
                  AppTextField(
                    controller: passwordController,
                    labelText: '',
                    isPassword: true,
                    keyboardType: TextInputType.visiblePassword,
                    textInputAction: TextInputAction.next,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordVisible ? Iconsax.eye : Iconsax.eye_slash,
                        color: Colors.grey,
                      ),
                      onPressed: () =>
                          setState(() => _isPasswordVisible = !_isPasswordVisible),
                    ),
                  ),
                  kVerticalMedSpace,
                  Text('Confirm Password', style: theme.textTheme.bodyLarge),
                  kVerticalSmallSpace,
                  AppTextField(
                    controller: confirmPasswordController,
                    labelText: '',
                    isPassword: true,
                    keyboardType: TextInputType.visiblePassword,
                    textInputAction: TextInputAction.next,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordVisible ? Iconsax.eye : Iconsax.eye_slash,
                        color: Colors.grey,
                      ),
                      onPressed: () =>
                          setState(() => _isPasswordVisible = !_isPasswordVisible),
                    ),
                  ),
                ],
              ),
              SizedBox(height: sectionSpacing(context) + 8),
              AppButton(
                text: 'Continue',
                onPressed: _isLoading
                    ? null
                    : () async {
                      final password = passwordController.text.trim();
                      final confirm = confirmPasswordController.text.trim();
                      if (password.isEmpty || confirm.isEmpty) {
                        showCustomSnackbar(
                            context: context,
                            type: SnackbarType.error,
                            message: 'Please fill in both fields');
                        return;
                      }
                      if (password != confirm) {
                        showCustomSnackbar(
                            context: context,
                            type: SnackbarType.error,
                            message: 'Passwords do not match');
                        return;
                      }
                      if (password.length < 6) {
                        showCustomSnackbar(
                            context: context,
                            type: SnackbarType.error,
                            message: 'Password must be at least 6 characters');
                        return;
                      }
                      setState(() => _isLoading = true);
                      final response =
                          await ResetPasswordWithOtpService.resetPassword(
                        email: widget.email,
                        code: widget.otpCode,
                        password: password,
                        passwordConfirmation: confirm,
                      );
                      setState(() => _isLoading = false);
                      if (response['success'] == true) {
                        showSuccessBottomSheet(
                            title: 'Success',
                            message: 'Your password has been reset!',
                            buttonText: 'Continue to Home',
                            onPressed: () {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        MainNavigationWrapper(startIndex: 0)),
                                (route) => false,
                              );
                            },
                            context: context);
                      } else {
                        showCustomSnackbar(
                            context: context,
                            type: SnackbarType.error,
                            message: ErrorMessages.snackbarFromLooseMap(
                              response,
                              fallback: 'Failed to reset password',
                            ));
                      }
                    },
              type: ButtonType.secondary,
              state:
                  _isLoading ? ButtonState.loading : ButtonState.defaultState,
            ),
          ],
        ),
      ),
    ),
    );
  }
}
