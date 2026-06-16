// lib/screens/edit_profile_screen.dart
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:netyark/api_service/profile_details.dart';
import 'package:netyark/api_service/update_profile_service.dart';
import 'package:netyark/utils/error_messages.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:netyark/widgets/commons.dart';
import 'package:netyark/widgets/text_formfield.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  EditProfileScreenState createState() => EditProfileScreenState();
}

class EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  String? _gender;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialize with default values or load existing profile data
    _fullNameController.text = "";
    _emailController.text = "";
    _dobController.text = "";
    _phoneController.text = "";

    _fetchProfileData();
  }

  Future<void> _fetchProfileData() async {
    try {
      final response = await ProfileApiService.getProfileData();

      if (response['success'] == true) {
        final customer = response['data']['customer'] ?? {};
        setState(() {
          _fullNameController.text = customer['name'] ?? '';
          _emailController.text = customer['email'] ?? '';
          _dobController.text = customer['date_of_birth'] ?? '';
          _phoneController.text = customer['phone'] ?? '';
          String? apiGender = customer['gender']?.toLowerCase();
          _gender = apiGender == 'male'
              ? 'Male'
              : apiGender == 'female'
                  ? 'Female'
                  : null;
        });
      } else {}
    } catch (e) {}
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _dobController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    setState(() {
      _dobController.text = DateFormat('yyyy-MM-dd').format(pickedDate!);
    });
  }

  Future<void> _updateProfile() async {
    // Validate form fields
    if (_fullNameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _phoneController.text.isEmpty ||
        _dobController.text.isEmpty ||
        _gender == null) {
      showCustomSnackbar(
          context: context,
          type: SnackbarType.error,
          message: 'Please fill all fields');

      return;
    }

    setState(() {
      _isLoading = true;
    });

    final response = await UpdateProfileApiService.updateProfile(
      name: _fullNameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      dateOfBirth: _dobController.text,
      gender: _gender!,
    );

    setState(() {
      _isLoading = false;
    });

    if (response['success'] == true) {
      debugPrint('response: $response');
      showCustomSnackbar(
        context: context,
        type: SnackbarType.success,
        message: response['message'],
      );
      Navigator.pop(context);
    } else {
      showCustomSnackbar(
          context: context,
          type: SnackbarType.error,
          message: ErrorMessages.snackbarFromLooseMap(
            response,
            fallback: 'Unable to update profile',
          ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Profile"),
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
          style: IconButton.styleFrom(
            shape: const CircleBorder(
              side: BorderSide(width: 0.2),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const CircleAvatar(
              backgroundColor: Colors.white,
              radius: 50,
              backgroundImage: AssetImage('images/profile.png'),
            ),
            const SizedBox(height: 24),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Full Name Field
                Text('Full name', style: theme.textTheme.bodyLarge),
                kVerticalSmallSpace,
                AppTextField(
                  labelText: 'Charles Turkson',
                  controller: _fullNameController,
                ),
                kVerticalMedSpace,

                // Date of Birth Field
                Text("Date of Birth", style: theme.textTheme.bodyLarge),
                kVerticalSmallSpace,
                AppTextField(
                  onTap: () => _selectDate(context),
                  labelText: "1994-12-12",
                  readOnly: false,
                  controller: _dobController,
                  suffixIcon: const Icon(Iconsax.calendar),
                ),
                kVerticalMedSpace,

                // Email Field
                Text('Email', style: theme.textTheme.bodyLarge),
                kVerticalSmallSpace,
                AppTextField(
                  labelText: 'charles@gmail.com',
                  controller: _emailController,
                ),
                kVerticalMedSpace,
                Text('Phone Number', style: theme.textTheme.bodyLarge),
                kVerticalSmallSpace,
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Image.network("https://flagcdn.com/w40/gh.png",
                              width: 24, height: 45),
                          kHorizontalSmallSpace,
                          const Text('+233')
                        ],
                      ),
                    ),
                    kHorizontalMedSpace,
                    Expanded(
                      child: AppTextField(
                        controller: _phoneController,
                        labelText: '',
                        keyboardType: TextInputType.phone,
                        readOnly: false,
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                  ],
                ),
                kVerticalMedSpace,

                Text('Gender', style: theme.textTheme.bodyLarge),
                kVerticalSmallSpace,
                DropdownTextfield(
                  items: const ["Male", "Female"],
                  value: _gender,
                  onChanged: (value) => setState(() => _gender = value),
                ),
              ],
            ),
            kVerticalLargeSpace,
            AppButton(
              text: 'Save Changes',
              onPressed: _updateProfile,
              type: ButtonType.secondary,
              state:
                  _isLoading ? ButtonState.loading : ButtonState.defaultState,
            ),
          ],
        ),
      ),
    );
  }
}
