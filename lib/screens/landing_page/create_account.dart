import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:netyark/api_service/base_url.dart';
import 'package:netyark/utils/error_messages.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/widgets/responsive.dart';
import 'package:netyark/screens/landing_page/sign_in.dart';
import 'package:netyark/widgets/text_formfield.dart';

class RegisterAccount extends StatefulWidget {
  const RegisterAccount({super.key});

  @override
  RegisterAccountState createState() => RegisterAccountState();
}

class RegisterAccountState extends State<RegisterAccount> {
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController countryController = TextEditingController();

  bool _isFormValid = false;
  bool _isLoading = false;
  final _formKey = GlobalKey<FormState>();

  static final RegExp _emailRegex =
      RegExp(r'^[\w.!#$%&*+/=?^`{|}~\-]+@[\w\-]+(\.[\w\-]+)+$');

  @override
  void initState() {
    super.initState();
    firstNameController.addListener(_validateForm);
    lastNameController.addListener(_validateForm);
    emailController.addListener(_validateForm);
    phoneController.addListener(_validateForm);
    passwordController.addListener(_validateForm);
    confirmPasswordController.addListener(_validateForm);
  }

  void _validateForm() {
    final email = emailController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;
    final phone = phoneController.text.trim();
    final firstName = firstNameController.text.trim();
    final lastName = lastNameController.text.trim();

    final isValid = firstName.isNotEmpty &&
        lastName.isNotEmpty &&
        email.isNotEmpty &&
        _emailRegex.hasMatch(email) &&
        phone.isNotEmpty &&
        phone.length >= 10 &&
        password.length >= 6 &&
        confirmPassword == password;

    if (isValid != _isFormValid) {
      setState(() => _isFormValid = isValid);
    }
  }

  Future<void> _registerUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final password = passwordController.text;

      final headers = <String, String>{
        'Content-Type': 'application/json',
        'X-API-KEY': apiKey,
      };

      final request = http.Request(
        'POST',
        Uri.parse('$baseUrl/guest/register'),
      );
      String? nullIfEmpty(TextEditingController c) {
        final value = c.text.trim();
        return value.isEmpty ? null : value;
      }

      request.body = json.encode({
        'first_name': firstNameController.text.trim(),
        'last_name': lastNameController.text.trim(),
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
        'address': nullIfEmpty(addressController),
        'city': nullIfEmpty(cityController),
        'state': nullIfEmpty(stateController),
        'country': nullIfEmpty(countryController),
        'password': password,
        'password_confirmation': confirmPasswordController.text,
      });
      request.headers.addAll(headers);

      String responseBody = '';
      int? statusCode;
      String? reasonPhrase;
      String? transportError;

      try {
        final streamed =
            await request.send().timeout(const Duration(seconds: 60));
        statusCode = streamed.statusCode;
        reasonPhrase = streamed.reasonPhrase;
        responseBody = await streamed.stream.bytesToString();
      } on TimeoutException {
        transportError = 'Request timed out. Please try again.';
      } catch (e) {
        final msg = e.toString().toLowerCase();
        if (msg.contains('socket') ||
            msg.contains('connection') ||
            msg.contains('network') ||
            msg.contains('failed host lookup') ||
            msg.contains('handshake')) {
          transportError = 'No internet connection. Please check your network.';
        } else {
          transportError = 'Something went wrong. Please try again.';
        }
      }

      if (transportError != null) {
        if (mounted) {
          showCustomSnackbar(
            context: context,
            type: SnackbarType.error,
            message: transportError,
          );
        }
        return;
      }

      Map<String, dynamic>? data;
      try {
        final decoded = json.decode(responseBody);
        if (decoded is Map<String, dynamic>) data = decoded;
      } catch (_) {}

      final isSuccess = statusCode != null &&
          statusCode >= 200 &&
          statusCode < 300;

      if (isSuccess) {
        if (mounted) {
          final okMessage = (data?['message'] ??
                  'Account created! Please sign in with email or phone.')
              .toString();
          showCustomSnackbar(
            context: context,
            type: SnackbarType.success,
            message: okMessage,
          );
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
          );
        }
        return;
      }

      final serverMessage = (data?['message'] ??
              data?['error'] ??
              reasonPhrase ??
              'Registration failed')
          .toString();

      if (mounted) {
        final combined = ErrorMessages.formatApiPayload(data);
        showCustomSnackbar(
          context: context,
          type: SnackbarType.error,
          message:
              combined.isNotEmpty ? combined : serverMessage,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    firstNameController.removeListener(_validateForm);
    lastNameController.removeListener(_validateForm);
    emailController.removeListener(_validateForm);
    phoneController.removeListener(_validateForm);
    passwordController.removeListener(_validateForm);
    confirmPasswordController.removeListener(_validateForm);
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    addressController.dispose();
    cityController.dispose();
    stateController.dispose();
    countryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: KeyboardFriendlyScrollBody(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  'images/yark_logo.png',
                  width: authHeaderLogoWidth(context),
                ),
                SizedBox(height: sectionSpacing(context) + 8),
                Text(
                  'Create Account',
                  style: theme.textTheme.headlineLarge!.copyWith(
                    fontSize: authScreenTitleFontSize(context),
                  ),
                ),
                SizedBox(height: smallSpacing(context)),
                Text(
                    'Create your account to enjoy free shipping, points on each purchase and more! ',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge),
                SizedBox(height: sectionSpacing(context) + 6),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('First Name',
                                    style: theme.textTheme.bodyLarge),
                                kVerticalSmallSpace,
                                AppTextField(
                                  labelText: 'Charles',
                                  controller: firstNameController,
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'First name is required';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          kHorizontalMedSpace,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Last Name',
                                    style: theme.textTheme.bodyLarge),
                                kVerticalSmallSpace,
                                AppTextField(
                                  labelText: 'Turkson',
                                  controller: lastNameController,
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Last name is required';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                      kVerticalMedSpace,
                      Text('Email', style: theme.textTheme.bodyLarge),
                      kVerticalSmallSpace,
                      AppTextField(
                        labelText: 'Input your email',
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Email is required';
                          }
                          if (!_emailRegex.hasMatch(value.trim())) {
                            return 'Enter a valid email';
                          }
                          return null;
                        },
                      ),
                      kVerticalMedSpace,
                      Text('Phone Number', style: theme.textTheme.bodyLarge),
                      AppTextField(
                        labelText: '0000000000',
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Phone number is required';
                          }
                          if (value.length < 10) {
                            return 'Enter a valid phone number';
                          }
                          return null;
                        },
                      ),
                      kVerticalMedSpace,
                      Text('Address', style: theme.textTheme.bodyLarge),
                      kVerticalSmallSpace,
                      AppTextField(
                        labelText: 'Street address (optional)',
                        controller: addressController,
                        keyboardType: TextInputType.streetAddress,
                        textInputAction: TextInputAction.next,
                      ),
                      kVerticalMedSpace,
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('City',
                                    style: theme.textTheme.bodyLarge),
                                kVerticalSmallSpace,
                                AppTextField(
                                  labelText: 'City (optional)',
                                  controller: cityController,
                                  textInputAction: TextInputAction.next,
                                ),
                              ],
                            ),
                          ),
                          kHorizontalMedSpace,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('State / Region',
                                    style: theme.textTheme.bodyLarge),
                                kVerticalSmallSpace,
                                AppTextField(
                                  labelText: 'State (optional)',
                                  controller: stateController,
                                  textInputAction: TextInputAction.next,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      kVerticalMedSpace,
                      Text('Country', style: theme.textTheme.bodyLarge),
                      kVerticalSmallSpace,
                      AppTextField(
                        labelText: 'Country (optional)',
                        controller: countryController,
                        textInputAction: TextInputAction.next,
                      ),
                      kVerticalMedSpace,
                      Text('Password', style: theme.textTheme.bodyLarge),
                      kVerticalSmallSpace,
                      AppTextField(
                        controller: passwordController,
                        labelText: 'Input your password',
                        isPassword: true,
                        keyboardType: TextInputType.visiblePassword,
                        textInputAction: TextInputAction.next,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Password is required';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),
                      kVerticalMedSpace,
                      Text('Confirm Password',
                          style: theme.textTheme.bodyLarge),
                      kVerticalSmallSpace,
                      AppTextField(
                        controller: confirmPasswordController,
                        labelText: 'Re-enter your password',
                        isPassword: true,
                        keyboardType: TextInputType.visiblePassword,
                        textInputAction: TextInputAction.done,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your password';
                          }
                          if (value != passwordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),
                      kVerticalMedSpace,
                    ],
                  ),
                  SizedBox(height: smallSpacing(context)),
                  AppButton(
                    text: 'Create Account',
                    type: ButtonType.secondary,
                    state: _isLoading
                        ? ButtonState.loading
                        : (_isFormValid
                            ? ButtonState.defaultState
                            : ButtonState.disabled),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        _registerUser();
                      }
                    },
                  ),
                  SizedBox(height: sectionSpacing(context)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Already have an account? ",
                        style: theme.textTheme.labelLarge,
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const LoginScreen()));
                        },
                        child: Text('Login',
                            style: theme.textTheme.labelLarge!.copyWith(
                              color: colorScheme.primary,
                            )),
                      ),
                    ],
                  ),
                  const PoweredByMicroma(),
                ],
              ),
            ),
          ),
        ),
    );
  }
}
