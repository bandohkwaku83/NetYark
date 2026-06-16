import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';
import 'package:netyark/widgets/app_theme.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.prefixIcon,
    this.suffixIcon,
    required this.labelText,
    this.isPassword = false,
    this.autoFocus = false,
    this.controller,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.done,
    this.onTap,
    this.readOnly = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.autoValidateMode,
    this.textAlign = TextAlign.start,
    this.onChanged,
    this.inputFormatters,
  });

  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String labelText;
  final bool isPassword;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Function()? onTap;
  final bool readOnly;
  final bool autoFocus;
  final int? maxLines;
  final int? maxLength;
  final int? minLines;
  final TextAlign textAlign;
  final AutovalidateMode? autoValidateMode;
  final ValueChanged<String>? onChanged;
  final List<TextInputFormatter>? inputFormatters;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    // Create a consistent border style to use in all states
   final borderStyle = OutlineInputBorder(
      borderRadius: kBorderSmallRadius,
      borderSide: BorderSide(color: colorScheme.onPrimary),
    );

    // Add shadow to the input decoration

return TextFormField(
      controller: widget.controller,
      validator: widget.validator,
      obscureText: widget.isPassword ? _obscureText : false,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      style: textTheme.titleMedium,
      autovalidateMode: widget.autoValidateMode ?? AutovalidateMode.onUserInteraction,
      onTap: widget.onTap,
      onChanged: widget.onChanged,
      readOnly: widget.readOnly,
      autofocus: widget.autoFocus,
      textAlign: widget.textAlign,
      inputFormatters: widget.inputFormatters,
      scrollPadding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 120,
      ),
      decoration: InputDecoration(
        enabledBorder: borderStyle,
        focusedBorder: borderStyle.copyWith(
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: kBorderSmallRadius,
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: kBorderSmallRadius,
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
        labelText: widget.labelText,
        contentPadding: kTextFieldPadding.copyWith(left: 15, right: 15),
        labelStyle: textTheme.bodyLarge!.copyWith(color: Colors.black45),
        floatingLabelBehavior: FloatingLabelBehavior.never,
        prefixIcon: widget.prefixIcon,
         suffixIcon: widget.suffixIcon ??
            (widget.isPassword
                ? IconButton(
                    icon: Icon(_obscureText ? Iconsax.eye_slash : Iconsax.eye),
                    onPressed: () {
                      setState(() {
                        _obscureText = !_obscureText;
                      });
                    },
                  )
                : null),

                
      ),
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      maxLength: widget.maxLength,
    );
  }
}

class DropdownTextfield extends StatelessWidget {
  final List<String> items;
  final String? value;
  final String? Function(String?)? validator;
  final Function(String?) onChanged;

  const DropdownTextfield({
    super.key,
    required this.items,
    this.validator,
    this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final borderStyle = OutlineInputBorder(
      borderRadius: kBorderSmallRadius,
      borderSide: BorderSide(color: Theme.of(context).colorScheme.outline),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<String>(
            initialValue: value != null && items.contains(value) ? value : null,
            decoration: InputDecoration(
              enabledBorder: borderStyle,
              focusedBorder: borderStyle.copyWith(
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                  width: 1.5,
                ),
              ),
              border: borderStyle,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              hintText: 'Select Gender', // Add hint for null value
            ),
            items: items
                .map((item) => DropdownMenuItem(
                      value: item,
                      child: Text(item),
                    ))
                .toList(),
            onChanged: onChanged,
            validator: validator ??
                (value) {
                  if (value == null) {
                    return 'Please select a gender';
                  }
                  return null;
                },
          ),
        ],
      ),
    );
  }
}