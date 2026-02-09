import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mutedColor = theme.colorScheme.onSurface.withOpacity(0.7);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Privacy Policy',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Last updated: ${DateTime.now().year}',
              style: theme.textTheme.bodySmall?.copyWith(color: mutedColor),
            ),
            const SizedBox(height: 24),
            _buildSection(
              'Introduction',
              'Weekly ("we", "our", or "us") is committed to protecting your privacy. This Privacy Policy explains how we collect, use, and safeguard your information when you use our mobile application.',
              theme,
              mutedColor,
            ),
            _buildSection(
              'Information We Collect',
              'Weekly stores all your data locally on your device. This includes:\n\n'
              '• Daily logs and reflections\n'
              '• Weekly goals and progress\n'
              '• App settings and preferences\n'
              '• Focus timer history\n\n'
              'We do not collect or store your personal data on external servers.',
              theme,
              mutedColor,
            ),
            _buildSection(
              'AI Features',
              'When you use AI-powered features (such as weekly summary generation), your log content may be sent to third-party AI services (like Groq) for processing. This data is:\n\n'
              '• Sent only when you explicitly request AI features\n'
              '• Not stored by us after processing\n'
              '• Subject to the third-party provider\'s privacy policy',
              theme,
              mutedColor,
            ),
            _buildSection(
              'Data Storage',
              'All your personal data is stored locally on your device using secure storage mechanisms. We do not have access to your data unless you explicitly choose to share it. If you uninstall the app, your local data will be deleted.',
              theme,
              mutedColor,
            ),
            _buildSection(
              'Data Security',
              'We implement appropriate technical measures to protect your locally stored data. However, no method of electronic storage is 100% secure, and we cannot guarantee absolute security.',
              theme,
              mutedColor,
            ),
            _buildSection(
              'Third-Party Services',
              'Our app may use third-party services that have their own privacy policies:\n\n'
              '• AI Services (Groq) - for generating summaries\n'
              '• App Stores (Google Play, Apple App Store)\n\n'
              'We encourage you to review their privacy policies.',
              theme,
              mutedColor,
            ),
            _buildSection(
              'Children\'s Privacy',
              'Weekly is not intended for children under 13. We do not knowingly collect personal information from children under 13.',
              theme,
              mutedColor,
            ),
            _buildSection(
              'Your Rights',
              'You have the right to:\n\n'
              '• Access your data (stored locally on your device)\n'
              '• Delete your data (by clearing app data or uninstalling)\n'
              '• Opt out of AI features\n'
              '• Export your data (through app settings when available)',
              theme,
              mutedColor,
            ),
            _buildSection(
              'Changes to This Policy',
              'We may update this Privacy Policy from time to time. We will notify you of any changes by updating the "Last updated" date. Continued use of the app constitutes acceptance of the updated policy.',
              theme,
              mutedColor,
            ),
            _buildSection(
              'Contact Us',
              'If you have questions about this Privacy Policy, please contact us through the app settings or our official channels.',
              theme,
              mutedColor,
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content, ThemeData theme, Color mutedColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: mutedColor,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
