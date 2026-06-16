import 'package:flutter/material.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:netyark/widgets/responsive.dart';
import 'package:netyark/screens/profile/account%20settings/change_password.dart';

class AccountSecurityScreen extends StatelessWidget {
  const AccountSecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back),
          style: IconButton.styleFrom(
            shape: CircleBorder(
              side: BorderSide(
                width: 0.2,
              ),
            ),
          ),
        ),
        title: Text('Account security'),
      ),
      body: Padding(
        padding: EdgeInsets.all(defaultPadding(context)),
        child: ListView(
          children: [
            _buildSecurityOption(
              context: context,
              title: 'Change password',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ChangePassword(),
                  ),
                );
              },
            ),
            kDivider,
            _buildSecurityOption(
              context: context,
              title: 'Two-step verification',
              onTap: () {},
            ),
            kDivider,
            _buildSecurityOption(
              context: context,
              title: 'Face ID',
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecurityOption({
    required BuildContext context,
    required String title,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);

    return ListTile(
      title: Text(
        title,
        style: theme.textTheme.bodyLarge,
      ),
      trailing: Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}
