import 'package:flutter/material.dart';
import 'package:netyark/api_service/login_service.dart';
import 'package:netyark/utils/error_messages.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/widgets/responsive.dart';
import 'package:netyark/widgets/main_screen.dart';
import 'package:netyark/widgets/text_formfield.dart';

class VerifyEmailScreen extends StatefulWidget {
  final String email;
  final String? bearerToken;

  const VerifyEmailScreen({
    super.key,
    required this.email,
    this.bearerToken,
  });

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final TextEditingController _codeController = TextEditingController();
  bool _isLoading = false;
  bool _isResending = false;
  final _formKey = GlobalKey<FormState>();

  Future<void> _verifyEmail() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await LoginApiService.verifyEmail(
        code: _codeController.text,
        bearerToken: widget.bearerToken,
      );

      if (response['success'] == true) {
        // Show success bottom sheet after verification
        showSuccessBottomSheet(
          title: 'Success',
          message: 'Your email has been verified successfully!',
          buttonText: 'Continue to Homepage',
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => MainNavigationWrapper(startIndex: 0),
              ),
            );
          },
          context: context,
        );
      } else {
        showCustomSnackbar(
            context: context,
            type: SnackbarType.error,
            message: ErrorMessages.snackbarFromLooseMap(
              response,
              fallback: 'Verification failed',
            ));
      }
    } catch (_) {
      showCustomSnackbar(
          context: context,
          type: SnackbarType.error,
          message: 'An error occured');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _resendCode() async {
    setState(() {
      _isResending = true;
    });

    try {
      final response = await LoginApiService.resendVerificationCode(
        email: widget.email,
      );

      if (response['success'] == true) {
        showCustomSnackbar(
            context: context,
            type: SnackbarType.success,
            message:
                response['message'] ?? 'Verification code sent successfully');
      } else {
        showCustomSnackbar(
            context: context,
            type: SnackbarType.error,
            message: ErrorMessages.snackbarFromLooseMap(
              response,
              fallback: 'Failed to resend code',
            ));
      }
    } catch (_) {
      showCustomSnackbar(
          context: context,
          type: SnackbarType.error,
          message: 'An error occured');
    } finally {
      setState(() {
        _isResending = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: KeyboardFriendlyScrollBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                'images/yark_logo.png',
                width: authHeaderLogoWidth(context),
              ),
              SizedBox(height: sectionSpacing(context) + 8),
              Text(
                'Verify Your Email',
                style: theme.textTheme.headlineLarge!.copyWith(
                  fontSize: authScreenTitleFontSize(context),
                ),
              ),
              SizedBox(height: smallSpacing(context)),
              Text(
                'A 6-digit code has been sent to ${widget.email}',
                style: theme.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: sectionSpacing(context) + 6),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Verification Code',
                        style: theme.textTheme.bodyLarge),
                    kVerticalSmallSpace,
                    AppTextField(
                      labelText: 'Enter 6-digit code',
                      controller: _codeController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter verification code';
                        }
                        if (value.length != 6) {
                          return 'Code must be 6 digits';
                        }
                        return null;
                      },
                    ),
                    kVerticalMedSpace,
                  ],
                ),
              ),
              SizedBox(height: sectionSpacing(context)),
              AppButton(
                text: 'Verify Email',
                type: ButtonType.secondary,
                state: _isLoading ? ButtonState.loading : ButtonState.defaultState,
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _verifyEmail();
                  }
                },
              ),
              SizedBox(height: smallSpacing(context)),
              TextButton(
                onPressed: _isResending ? null : _resendCode,
                child: _isResending
                    ? const CircularProgressIndicator.adaptive()
                    : Text(
                        'Resend Code',
                        style: theme.textTheme.bodyLarge!.copyWith(
                          color: colorScheme.primary,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
