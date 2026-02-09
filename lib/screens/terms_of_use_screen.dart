import 'package:flutter/material.dart';

class TermsOfUseScreen extends StatelessWidget {
  const TermsOfUseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mutedColor = theme.colorScheme.onSurface.withOpacity(0.7);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms of Use'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Terms of Use',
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
              'Acceptance of Terms',
              'By downloading, installing, or using Weekly, you agree to be bound by these Terms of Use. If you do not agree to these terms, please do not use the app.',
              theme,
              mutedColor,
            ),
            _buildSection(
              'Description of Service',
              'Weekly is a personal productivity and reflection app designed to help you track daily activities, set goals, and review your weekly progress. The app includes features such as daily logging, weekly reviews, AI-powered summaries, and focus timers.',
              theme,
              mutedColor,
            ),
            _buildSection(
              'User Responsibilities',
              'You are responsible for maintaining the confidentiality of your data. You agree to use the app only for lawful purposes and in accordance with these Terms. You must not use the app in any way that could damage, disable, or impair the service.',
              theme,
              mutedColor,
            ),
            _buildSection(
              'Intellectual Property',
              'All content, features, and functionality of Weekly, including but not limited to text, graphics, logos, and software, are owned by Weekly and are protected by copyright and other intellectual property laws.',
              theme,
              mutedColor,
            ),
            _buildSection(
              'Data Storage',
              'Your data is stored locally on your device. We do not have access to your personal logs, goals, or reflections unless you explicitly choose to share them. AI features may send anonymized data to third-party services for processing.',
              theme,
              mutedColor,
            ),
            _buildSection(
              'Disclaimer of Warranties',
              'Weekly is provided "as is" without warranties of any kind, either express or implied. We do not guarantee that the app will be error-free or uninterrupted.',
              theme,
              mutedColor,
            ),
            _buildSection(
              'Limitation of Liability',
              'To the fullest extent permitted by law, Weekly shall not be liable for any indirect, incidental, special, or consequential damages arising from your use of the app.',
              theme,
              mutedColor,
            ),
            _buildSection(
              'Changes to Terms',
              'We reserve the right to modify these Terms at any time. Continued use of the app after changes constitutes acceptance of the new Terms.',
              theme,
              mutedColor,
            ),
            _buildSection(
              'Contact',
              'If you have any questions about these Terms, please contact us through the app settings or our official channels.',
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
