import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/widgets/responsive.dart';
import 'package:netyark/screens/landing_page/forgot_password/new_password.dart';

class OTPScreen extends StatefulWidget {
  final String email;
  const OTPScreen({super.key, required this.email});

  @override
  OTPScreenState createState() => OTPScreenState();
}

class OTPScreenState extends State<OTPScreen> {
  final List<TextEditingController> _controllers =
      List.generate(4, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (index) => FocusNode());

  bool _isFormValid = false;

  @override
  void initState() {
    super.initState();

    for (var controller in _controllers) {
      controller.addListener(_updateFormValidity);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNodes[0].requestFocus();
    });
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.removeListener(_updateFormValidity);
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _updateFormValidity() {
    setState(() {
      _isFormValid = _controllers.every((controller) =>
          controller.text.isNotEmpty &&
          RegExp(r'^\d$').hasMatch(controller.text));
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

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
                'OTP Code Verification',
                style: theme.textTheme.headlineLarge!.copyWith(
                  fontSize: authScreenTitleFontSize(context),
                ),
              ),
              SizedBox(height: sectionSpacing(context)),
              Text(
                'We have sent an OTP code to your email',
                style: theme.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: smallSpacing(context)),
              Text(
                'Cha***@gmail.com.',
                style: theme.textTheme.bodyLarge,
              ),
              SizedBox(height: sectionSpacing(context) + 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: SizedBox(
                      width: 50,
                      height: 50,
                      child: TextField(
                        controller: _controllers[index],
                        scrollPadding: EdgeInsets.only(
                          bottom:
                              MediaQuery.viewInsetsOf(context).bottom + 100,
                        ),
                        focusNode: _focusNodes[index],
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        maxLength: 1,
                        decoration: InputDecoration(
                          counterText: '',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: colorScheme.primary),
                          ),
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: (value) {
                          if (value.length == 1 && index < 3) {
                            _focusNodes[index + 1].requestFocus();
                          } else if (value.isEmpty && index > 0) {
                            _focusNodes[index - 1].requestFocus();
                          }
                        },
                      ),
                    ),
                  );
                }),
              ),
              SizedBox(height: sectionSpacing(context) + 8),
              AppButton(
                text: 'Continue',
                type: ButtonType.secondary,
                state: _isFormValid
                    ? ButtonState.defaultState
                    : ButtonState.disabled,
                onPressed: () {
                  if (_isFormValid) {
                    final code = _controllers.map((c) => c.text).join();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CreateNewPassword(
                          email: widget.email,
                          otpCode: code,
                        ),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
