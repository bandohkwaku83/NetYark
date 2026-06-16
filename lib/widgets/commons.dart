import 'package:flutter/material.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:netyark/widgets/responsive.dart';

/// Assigned to [MaterialApp.scaffoldMessengerKey] so snackbars clear modal routes
/// (e.g. bottom sheets) instead of rendering behind them.
final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

enum ButtonType {
  primary,
  secondary,
  outline,
  outlinePrimary,
  outlineSecondary
}

enum ButtonState { defaultState, pressed, disabled, loading }

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonType type;
  final ButtonState state;
  final double? width;
  final double height;
  final EdgeInsetsGeometry? padding;
  final TextStyle? textStyle;
  final bool fullWidth;
  final bool disabled;
  final Widget? child;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.type = ButtonType.primary,
    this.state = ButtonState.defaultState,
    this.width,
    this.height = 55,
    this.padding,
    this.textStyle,
    this.fullWidth = true,
    this.disabled = false,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDisabled = state == ButtonState.disabled || onPressed == null;
    final isLoading = state == ButtonState.loading;

    Color backgroundColor;
    Color textColor;
    Color borderColor = Colors.transparent;
    double borderWidth = 0;

    switch (type) {
      case ButtonType.primary:
        backgroundColor = isDisabled
            ? colorScheme.primary.withAlpha(5)
            : state == ButtonState.pressed
                ? colorScheme.primary.withAlpha(5)
                : colorScheme.primary;
        textColor = Colors.white;
        break;
      case ButtonType.secondary:
        backgroundColor = isDisabled
            ? colorScheme.secondary.withAlpha(70)
            : state == ButtonState.pressed
                ? colorScheme.secondary.withAlpha(70)
                : colorScheme.secondary;
        textColor = Colors.white;
        break;
      case ButtonType.outline:
      case ButtonType.outlinePrimary:
        backgroundColor = Colors.transparent;
        borderColor = isDisabled
            ? colorScheme.primary.withAlpha(50)
            : colorScheme.primary;
        textColor = isDisabled
            ? colorScheme.primary.withAlpha(50)
            : colorScheme.primary;
        borderWidth = 1.5;
        break;
      case ButtonType.outlineSecondary:
        backgroundColor = Colors.transparent;
        borderColor = isDisabled
            ? colorScheme.secondary.withAlpha(50)
            : colorScheme.secondary;
        textColor = isDisabled
            ? colorScheme.secondary.withAlpha(50)
            : colorScheme.secondary;
        borderWidth = 1.5;
        break;
    }

    return SizedBox(
      width: fullWidth ? double.infinity : width,
      height: height,
      child: ElevatedButton(
        onPressed: (isDisabled || isLoading) ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          disabledBackgroundColor: backgroundColor,
          disabledForegroundColor: textColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: (type == ButtonType.outline ||
                    type == ButtonType.outlinePrimary ||
                    type == ButtonType.outlineSecondary)
                ? BorderSide(
                    color: borderColor,
                    width: borderWidth,
                  )
                : BorderSide.none,
          ),
          elevation: 0,
          padding: padding,
        ),
        child: child ??
            (isLoading
                ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator.adaptive(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(textColor),
                    ),
                  )
                : Text(
                    text,
                    style: textStyle ??
                        theme.textTheme.titleMedium!.copyWith(
                          color: textColor,
                          fontWeight: (type == ButtonType.outline ||
                                  type == ButtonType.outlinePrimary ||
                                  type == ButtonType.outlineSecondary)
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                  )),
      ),
    );
  }
}

class CancelButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  const CancelButton({super.key, required this.text, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: kBorderRadius,
            side: BorderSide(color: colorScheme.onPrimary, width: 1),
          ),
        ),
        child: Text(
          text,
          style: theme.textTheme.titleMedium!
              .copyWith(color: colorScheme.onPrimary),
        ),
      ),
    );
  }
}

Future<bool> showConfirmationBottomSheet(
    {required BuildContext context,
    required String title,
    required String message,
    required String buttonText,
    required VoidCallback onPressed}) async {
  final theme = Theme.of(context);

  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (context) => Stack(
      children: [
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: Material(
            elevation: 5,
            borderRadius: kBorderMediumRadius,
            child: Container(
              padding: EdgeInsets.all(defaultPadding(context)),
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: kBorderMediumRadius),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title,
                      style: theme.textTheme.titleLarge!
                          .copyWith(color: Colors.red)),
                  SizedBox(height: 8),
                  Text(
                    message,
                    style: theme.textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  kVerticalMedSpace,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8.0),
                            child: CancelButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                text: 'Cancel')),
                      ),
                      Expanded(
                        child: Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8.0),
                            child: AppButton(
                                text: buttonText,
                                type: ButtonType.secondary,
                                onPressed: onPressed)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );

  return result ?? false;
}

Future<bool> showSuccessBottomSheet(
    {required BuildContext context,
    required String title,
    required String message,
    required String buttonText,
    required VoidCallback onPressed}) async {
  final theme = Theme.of(context);

  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (context) => Stack(
      children: [
        Positioned(
          left: 16,
          right: 16,
          bottom: 30,
          child: Material(
            elevation: 5,
            borderRadius: kBorderMediumRadius,
            child: Container(
              padding: EdgeInsets.all(defaultPadding(context)),
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: kBorderMediumRadius),
              child: Padding(
                padding: EdgeInsets.all(defaultPadding(context) + 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'images/confirmation.png',
                      height: 180,
                    ),
                    Text(
                      title,
                      style:
                          theme.textTheme.headlineLarge!.copyWith(fontSize: 24),
                    ),
                    SizedBox(height: 8),
                    Text(
                      message,
                      style: theme.textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16),
                    AppButton(
                      text: buttonText,
                      onPressed: onPressed,
                      type: ButtonType.secondary,
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  return result ?? false;
}

enum SnackbarType { success, error }

void showCustomSnackbar({
  required BuildContext context,
  required SnackbarType type,
  required String message,
}) {
  final messenger = rootScaffoldMessengerKey.currentState;
  final themeContext = messenger?.context ?? context;
  final theme = Theme.of(themeContext);

  final snackBar = SnackBar(
    duration: Duration(
      seconds: message.contains('\n') || message.length > 120 ? 8 : 4,
    ),
    content: Row(
      children: [
        Icon(
          type == SnackbarType.success ? Icons.check_circle : Icons.warning,
          color:
              type == SnackbarType.success ? Colors.green : Color(0xFF6E330C),
        ),
        SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            style: theme.textTheme.labelLarge!.copyWith(
                color: type == SnackbarType.success
                    ? Colors.green
                    : Color(0xFF6E330C)),
          ),
        ),
      ],
    ),
    backgroundColor:
        type == SnackbarType.success ? Color(0xFFCBF5E5) : Color(0xFFF8C9D2),
    behavior: SnackBarBehavior.floating,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    ),
  );

  if (messenger != null) {
    messenger.showSnackBar(snackBar);
  } else {
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}

/// Footer for login, create account and onboarding: "Powered by Microma Technologies" + logo.
class PoweredByMicroma extends StatelessWidget {
  const PoweredByMicroma({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'images/Micro.png',
            height: 20,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
          const SizedBox(width: 8),
          Text(
            'Powered by Microma Technologies',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}
