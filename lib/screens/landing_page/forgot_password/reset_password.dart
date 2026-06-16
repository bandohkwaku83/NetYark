import 'package:flutter/material.dart';
import 'package:netyark/api_service/reset_password/otp_reset_password_service.dart';
import 'package:netyark/utils/error_messages.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/widgets/responsive.dart';
import 'package:netyark/screens/landing_page/forgot_password/otp_verification.dart';
import 'package:netyark/widgets/text_formfield.dart';

class ResetPassword extends StatefulWidget {
  const ResetPassword({super.key});

  @override
  ResetPasswordState createState() => ResetPasswordState();
}

class ResetPasswordState extends State<ResetPassword> {
  final TextEditingController emailController = TextEditingController();
  bool _isFormValid = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    emailController.addListener(_validateForm);
  }

  void _validateForm() {
    final email = emailController.text.trim();

    setState(() {
      _isFormValid = email.isNotEmpty;
    });
  }

  Future<void> _requestPasswordReset() async {
    if (!_isFormValid) return;

    setState(() => _isLoading = true);

    final response = await ResetPasswordApiService.requestPasswordReset(
      email: emailController.text.trim(),
    );

    setState(() => _isLoading = false);

    if (response['success'] == true) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OTPScreen(email: emailController.text.trim()),
        ),
      );
    } else {
      showCustomSnackbar(
        context: context,
        type: SnackbarType.error,
        message: ErrorMessages.snackbarFromLooseMap(
          response,
          fallback: 'Password reset request failed',
        ),
      );
    }
  }

  @override
  void dispose() {
    emailController.removeListener(_validateForm);
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
          title: Image.asset(
        'images/yark_logo.png',
        width: authHeaderLogoWidth(context),
      )),
      body: SafeArea(
        child: KeyboardFriendlyScrollBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: sectionSpacing(context) + 8),
              Text(
                'Reset Your Password',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineLarge!.copyWith(
                  fontSize: authScreenTitleFontSize(context),
                ),
              ),
              SizedBox(height: smallSpacing(context)),
              Text(
                'Please enter your email and we will send an OTP code in the next step to reset your password',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
              SizedBox(height: sectionSpacing(context) + 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Email', style: theme.textTheme.bodyLarge),
                  kVerticalSmallSpace,
                  AppTextField(
                    labelText: 'Input your email',
                    controller: emailController,
                  ),
                ],
              ),
              SizedBox(height: sectionSpacing(context) + 8),
              AppButton(
                text: 'Continue',
                type: ButtonType.secondary,
                state: _isLoading
                    ? ButtonState.loading
                    : (_isFormValid
                        ? ButtonState.defaultState
                        : ButtonState.disabled),
                onPressed: _requestPasswordReset,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
