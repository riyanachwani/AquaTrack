import 'package:flutter/material.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  static const _sections = [
    (
      title: 'Introduction',
      body:
          "Welcome to AquaTrack! Your privacy is important to us. This Privacy Policy explains how we collect, use, and safeguard your information.",
    ),
    (
      title: 'Information We Collect',
      body:
          "• Personal Data: When you create an account, we collect your name, email, age, gender, weight, and other health-related details.\n"
          "• Usage Data: We collect data on how you use the app, such as water intake logs and app interactions.\n"
          "• Device Information: We may collect details about your device, such as model and OS version.",
    ),
    (
      title: 'How We Use Your Information',
      body: "• To provide and improve the app’s functionality.\n"
          "• To personalize your experience.\n"
          "• To analyze usage trends and improve user experience.\n"
          "• To ensure data security and prevent unauthorized access.",
    ),
    (
      title: 'Data Security',
      body:
          "We take data security seriously and implement appropriate measures to protect your personal information.",
    ),
    (
      title: 'Third-Party Services',
      body:
          "We may use third-party services for analytics or storage. These services have their own privacy policies.",
    ),
    (
      title: 'Changes to this Policy',
      body:
          "We may update this Privacy Policy from time to time. Any changes will be reflected in the app.",
    ),
    (
      title: 'Contact Us',
      body:
          "If you have any questions about this Privacy Policy, please contact us at support@aquatrack.com.",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy policy')),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        itemCount: _sections.length + 1,
        separatorBuilder: (_, __) => const SizedBox.shrink(),
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                'How AquaTrack collects, uses and protects your information.',
                style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
              ),
            );
          }
          final section = _sections[i - 1];
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 40,
                  child: Text(i.toString().padLeft(2, '0'),
                      style: text.labelMedium?.copyWith(color: scheme.primary)),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(section.title.toUpperCase(),
                          style: text.titleMedium?.copyWith(
                              fontFamily: 'Barlow Condensed',
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8)),
                      const SizedBox(height: 6),
                      Text(section.body,
                          style: text.bodyMedium
                              ?.copyWith(color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
