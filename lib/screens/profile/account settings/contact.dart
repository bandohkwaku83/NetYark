import 'package:flutter/material.dart';
import 'package:netyark/widgets/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Could not launch $url';
    }
  }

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
        title: Text('Contact us'),
      ),
      body: Padding(
        padding: kPaddingAll,
        child: ListView(
          children: [
            _buildContactOption(
              context: context,
              icon: 'images/icons/whatsapp.png',
              title: 'WhatsApp',
              onTap: () {
                _launchUrl('https://wa.me/1234567890');
              },
            ),
            kDivider,
            _buildContactOption(
              context: context,
              icon: 'images/icons/instagram.png',
              title: 'Instagram',
              onTap: () {
                _launchUrl('https://www.instagram.com/yourusername');
              },
            ),
            kDivider,
            _buildContactOption(
              context: context,
              icon: 'images/icons/messenger.png',
              title: 'Messenger',
              onTap: () {
                _launchUrl('https://m.me/yourusername');
              },
            ),
            kDivider,
            _buildContactOption(
              context: context,
              icon: 'images/icons/telephone.png',
              title: 'Phone call',
              onTap: () {
                _launchUrl('tel:+1234567890');
              },
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildContactOption({
    required BuildContext context,
    required String icon,
    required String title,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: colorScheme.onSecondary,
        child: Image.asset(
          icon,
          width: 20,
          height: 20,
        ),
      ),
      title: Text(
        title,
        style: theme.textTheme.bodyLarge,
      ),
      trailing: Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}
