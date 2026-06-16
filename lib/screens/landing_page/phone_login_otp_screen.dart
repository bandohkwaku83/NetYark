import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:netyark/api_service/login_service.dart';
import 'package:netyark/utils/error_messages.dart';
import 'package:netyark/screens/landing_page/verify_email_screen.dart';
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/widgets/main_screen.dart';
import 'package:netyark/widgets/responsive.dart';
import 'package:netyark/widgets/text_formfield.dart';

/// Step 2 of phone login: user enters OTP from SMS after [PhoneLoginOtpScreen]
/// was opened from the sign-in screen (step 1 already called `/guest/login`
/// with `login_method` + `phone` only).
class PhoneLoginOtpScreen extends StatefulWidget {
  const PhoneLoginOtpScreen({super.key, required this.phone});

  /// Same normalized value used for the OTP request (digits, no spaces).
  final String phone;

  @override
  State<PhoneLoginOtpScreen> createState() => _PhoneLoginOtpScreenState();
}

class _PhoneLoginOtpScreenState extends State<PhoneLoginOtpScreen> {
  final TextEditingController _otpController = TextEditingController();
  bool _isLoading = false;
  bool _isResending = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  String get _maskedPhone {
    final p = widget.phone;
    if (p.length <= 4) return p;
    return '••••${p.substring(p.length - 4)}';
  }

  Future<void> _verify() async {
    final code = _otpController.text.trim();
    if (code.length != 6) return;

    setState(() => _isLoading = true);
    final response = await LoginApiService.verifyPhoneLoginWithOtp(
      phone: widget.phone,
      code: code,
    );
    setState(() => _isLoading = false);

    if (!mounted) return;

    if (response['success'] == true) {
      final token = response['token'] ??
          response['data']?['data']?['access_token'] ??
          response['data']?['access_token'];
      if (token == null) {
        showCustomSnackbar(
          context: context,
          type: SnackbarType.error,
          message: 'Login succeeded but no access token was returned.',
        );
        return;
      }

      final needsEmailVerification =
          !LoginApiService.isEmailVerified(response);
      final email = LoginApiService.userEmailFromLoginResponse(response);

      if (needsEmailVerification) {
        if (email == null) {
          showCustomSnackbar(
            context: context,
            type: SnackbarType.error,
            message:
                'Please verify your email, but no email is on your profile. Contact support or sign in with email.',
          );
          return;
        }
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => VerifyEmailScreen(
              email: email,
              bearerToken: token.toString(),
            ),
          ),
          (_) => false,
        );
        return;
      }

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const MainNavigationWrapper(startIndex: 0),
        ),
        (_) => false,
      );
    } else {
      if (LoginApiService.shouldNavigateToEmailVerification(response)) {
        final t = response['token']?.toString().trim();
        final tokenStr = (t == null || t.isEmpty) ? null : t;
        final email = LoginApiService.userEmailFromLoginResponse(response);
        if (tokenStr != null && email != null) {
          if (!mounted) return;
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => VerifyEmailScreen(
                email: email,
                bearerToken: tokenStr,
              ),
            ),
            (_) => false,
          );
          return;
        }
      }
      showCustomSnackbar(
        context: context,
        type: SnackbarType.error,
        message: ErrorMessages.snackbarFromLooseMap(
          response,
          fallback: 'Verification failed. Please try again',
        ),
      );
    }
  }

  Future<void> _resend() async {
    setState(() => _isResending = true);
    final response = await LoginApiService.requestPhoneLoginOtp(widget.phone);
    setState(() => _isResending = false);

    if (!mounted) return;

    if (response['success'] == true) {
      showCustomSnackbar(
        context: context,
        type: SnackbarType.success,
        message: response['message'] ?? 'Code sent again',
      );
    } else {
      showCustomSnackbar(
        context: context,
        type: SnackbarType.error,
        message: ErrorMessages.snackbarFromLooseMap(
          response,
          fallback: 'Could not resend code',
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final code = _otpController.text.trim();
    final otpReady = code.length == 6;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text('Enter code'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: KeyboardFriendlyScrollBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: sectionSpacing(context)),
              Text(
                'We sent a verification code to\n$_maskedPhone',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
              SizedBox(height: sectionSpacing(context) + 4),
              Text('Verification code', style: theme.textTheme.bodyLarge),
              const SizedBox(height: 8),
              AppTextField(
                controller: _otpController,
                labelText: 'Enter the 6-digit code from SMS',
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                maxLength: 6,
                autoFocus: true,
                autoValidateMode: AutovalidateMode.disabled,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                onChanged: (_) => setState(() {}),
              ),
              SizedBox(height: sectionSpacing(context) + 8),
              AppButton(
                text: 'Verify & sign in',
                type: ButtonType.secondary,
                state: _isLoading
                    ? ButtonState.loading
                    : (otpReady
                        ? ButtonState.defaultState
                        : ButtonState.disabled),
                onPressed: otpReady ? _verify : null,
              ),
              TextButton(
                onPressed: _isResending || _isLoading ? null : _resend,
                child: _isResending
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        'Resend code',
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
