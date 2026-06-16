import 'package:flutter/material.dart';
import 'package:netyark/api_service/login_service.dart';
import 'package:netyark/utils/error_messages.dart';
import 'package:netyark/screens/landing_page/phone_login_otp_screen.dart';
import 'package:netyark/screens/landing_page/verify_email_screen.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/widgets/responsive.dart';
import 'package:netyark/widgets/main_screen.dart';
import 'package:netyark/screens/landing_page/create_account.dart';
import 'package:netyark/screens/landing_page/forgot_password/reset_password.dart';
import 'package:netyark/widgets/text_formfield.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  LoginScreenState createState() => LoginScreenState();
}

class LoginScreenState extends State<LoginScreen> {
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _rememberMe = true;
  bool _isFormValid = false;
  bool _isLoading = false;
  LoginMethod _loginMethod = LoginMethod.emailPassword;

  @override
  void initState() {
    super.initState();
    _identifierController.addListener(_validateForm);
    _passwordController.addListener(_validateForm);
  }

  void _validateForm() {
    setState(() {
      if (_loginMethod == LoginMethod.emailPassword) {
        _isFormValid = _identifierController.text.trim().isNotEmpty &&
            _passwordController.text.trim().isNotEmpty;
      } else {
        _isFormValid =
            _identifierController.text.trim().isNotEmpty;
      }
    });
  }

  void _onLoginMethodChanged(LoginMethod method) {
    if (_loginMethod == method) return;
    setState(() {
      _loginMethod = method;
      _identifierController.clear();
      _passwordController.clear();
    });
  }

  void _goToEmailVerification({
    required String email,
    required Map<String, dynamic> response,
    String? token,
  }) {
    final msg = response['message']?.toString().trim();
    showCustomSnackbar(
      context: context,
      type: SnackbarType.success,
      message: msg != null && msg.isNotEmpty
          ? ErrorMessages.forSnackBar(msg)
          : 'Please verify your email to continue.',
    );
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => VerifyEmailScreen(
          email: email,
          bearerToken: token,
        ),
      ),
    );
  }

  Future<void> _submitEmailLogin() async {
    if (!_isFormValid) return;

    setState(() => _isLoading = true);

    final response = await LoginApiService.loginUser(
      email: _identifierController.text.trim(),
      password: _passwordController.text.trim(),
    );

    setState(() => _isLoading = false);

    if (response['success'] == true) {
      final token = response['token'] ??
          response['data']?['data']?['access_token'] ??
          response['data']?['access_token'];
      if (token == null) {
        if (!mounted) return;
        showCustomSnackbar(
          context: context,
          type: SnackbarType.error,
          message: 'Login succeeded but no access token was returned.',
        );
        return;
      }

      final email = _identifierController.text.trim();
      final needsEmailVerification =
          !LoginApiService.isEmailVerified(response);

      if (!mounted) return;
      if (needsEmailVerification) {
        _goToEmailVerification(
          email: email,
          response: response,
          token: token.toString(),
        );
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => const MainNavigationWrapper(startIndex: 0)),
      );
      if (!mounted) return;
      showCustomSnackbar(
        context: context,
        type: SnackbarType.success,
        message: response['message'] ?? 'Login successful',
      );
    } else {
      if (!mounted) return;
      if (LoginApiService.shouldNavigateToEmailVerification(response)) {
        final email = _identifierController.text.trim();
        final t = response['token']?.toString().trim();
        final tokenStr = (t == null || t.isEmpty) ? null : t;
        _goToEmailVerification(
          email: email,
          response: response,
          token: tokenStr,
        );
        return;
      }
      showCustomSnackbar(
        context: context,
        type: SnackbarType.error,
        message: ErrorMessages.snackbarFromLooseMap(
          response,
          fallback: 'Login failed. Please try again',
        ),
      );
    }
  }

  Future<void> _requestPhoneOtp() async {
    if (!_isFormValid) return;

    setState(() => _isLoading = true);

    final phone = LoginApiService.normalizePhone(_identifierController.text);
    if (phone.isEmpty) {
      setState(() => _isLoading = false);
      return;
    }

    final response = await LoginApiService.requestPhoneLoginOtp(phone);

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (response['success'] == true) {
      showCustomSnackbar(
        context: context,
        type: SnackbarType.success,
        message: response['message'] ?? 'OTP sent successfully',
      );
      if (!mounted) return;
      Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => PhoneLoginOtpScreen(phone: phone),
        ),
      );
    } else {
      showCustomSnackbar(
        context: context,
        type: SnackbarType.error,
        message: ErrorMessages.snackbarFromLooseMap(
          response,
          fallback: 'Could not send OTP. Please try again',
        ),
      );
    }
  }

  Future<void> _onPrimaryPressed() async {
    if (_loginMethod == LoginMethod.emailPassword) {
      await _submitEmailLogin();
    } else {
      await _requestPhoneOtp();
    }
  }

  @override
  void dispose() {
    _identifierController.removeListener(_validateForm);
    _passwordController.removeListener(_validateForm);
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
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
                'Hi, Welcome Back 👋',
                style: theme.textTheme.headlineLarge!.copyWith(
                  fontSize: authScreenTitleFontSize(context),
                ),
              ),
              SizedBox(height: smallSpacing(context)),
              Text('Sign in to your account',
                  style: theme.textTheme.bodyLarge),
              SizedBox(height: sectionSpacing(context) + 6),
              _buildForm(theme, colorScheme),
              SizedBox(height: smallSpacing(context)),
              _buildRememberMeAndForgotPassword(theme, colorScheme),
              SizedBox(height: sectionSpacing(context)),
              AppButton(
                text: _primaryButtonLabel(),
                type: ButtonType.secondary,
                state: _isLoading
                    ? ButtonState.loading
                    : (_isFormValid
                        ? ButtonState.defaultState
                        : ButtonState.disabled),
                onPressed: _onPrimaryPressed,
              ),
              SizedBox(height: sectionSpacing(context)),
              _buildRegisterPrompt(theme, colorScheme),
              const PoweredByMicroma(),
            ],
          ),
        ),
      ),
    );
  }

  String _primaryButtonLabel() {
    if (_loginMethod == LoginMethod.emailPassword) return 'Login';
    return 'Send verification code';
  }

  Widget _buildForm(ThemeData theme, ColorScheme colorScheme) {
    final isEmail = _loginMethod == LoginMethod.emailPassword;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLoginMethodToggle(theme, colorScheme),
        kVerticalMedSpace,
        Text(isEmail ? 'Email' : 'Phone', style: theme.textTheme.bodyLarge),
        kVerticalSmallSpace,
        AppTextField(
          key: ValueKey('$_loginMethod'),
          labelText: isEmail ? 'Enter your email' : 'Enter your phone number',
          controller: _identifierController,
          keyboardType:
              isEmail ? TextInputType.emailAddress : TextInputType.phone,
        ),
        if (isEmail) ...[
          kVerticalMedSpace,
          Text('Password', style: theme.textTheme.bodyLarge),
          kVerticalSmallSpace,
          AppTextField(
            controller: _passwordController,
            labelText: 'Enter your password',
            isPassword: true,
            keyboardType: TextInputType.visiblePassword,
          ),
        ],
      ],
    );
  }

  Widget _buildLoginMethodToggle(ThemeData theme, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withAlpha(90),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildMethodTab(
            theme: theme,
            colorScheme: colorScheme,
            label: 'Email',
            method: LoginMethod.emailPassword,
          ),
          _buildMethodTab(
            theme: theme,
            colorScheme: colorScheme,
            label: 'Phone',
            method: LoginMethod.phone,
          ),
        ],
      ),
    );
  }

  Widget _buildMethodTab({
    required ThemeData theme,
    required ColorScheme colorScheme,
    required String label,
    required LoginMethod method,
  }) {
    final selected = _loginMethod == method;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _onLoginMethodChanged(method),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? colorScheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: theme.textTheme.bodyLarge!.copyWith(
              color: selected ? Colors.white : Colors.black87,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRememberMeAndForgotPassword(
      ThemeData theme, ColorScheme colorScheme) {
    final isEmail = _loginMethod == LoginMethod.emailPassword;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isEmail)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Checkbox(
                    value: _rememberMe,
                    onChanged: (value) =>
                        setState(() => _rememberMe = value ?? false),
                    checkColor: Colors.white,
                    fillColor: WidgetStateProperty.resolveWith((states) =>
                        states.contains(WidgetState.selected)
                            ? colorScheme.primary
                            : Colors.white),
                  ),
                  Text('Remember me', style: theme.textTheme.bodyLarge),
                ],
              ),
              TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 0),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ResetPassword()),
                  );
                },
                child: Text(
                  'Forgot Password?',
                  style: theme.textTheme.bodyLarge!
                      .copyWith(color: colorScheme.primary),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildRegisterPrompt(ThemeData theme, ColorScheme colorScheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text("Don't have an account? ", style: theme.textTheme.labelLarge),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RegisterAccount()),
            );
          },
          child: Text(
            'Register',
            style: theme.textTheme.labelLarge!
                .copyWith(color: colorScheme.primary),
          ),
        ),
      ],
    );
  }
}
