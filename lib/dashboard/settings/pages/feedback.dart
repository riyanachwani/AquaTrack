import 'package:aquatrack/widgets/brand.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final TextEditingController _feedbackController = TextEditingController();

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submitFeedback() async {
    final feedback = _feedbackController.text.trim();
    if (feedback.length < 5) {
      _showMessage('Please write a little more before sending.');
      return;
    }
    final emailUri = Uri(
      scheme: 'mailto',
      path: 'riyanachwani22@gmail.com',
      // Uri encodes spaces as '+' in queryParameters, which many mail apps
      // show literally, so build the query by hand.
      query: 'subject=${Uri.encodeComponent('AquaTrack feedback')}'
          '&body=${Uri.encodeComponent(feedback)}',
    );
    try {
      final opened = await launchUrl(emailUri);
      if (!mounted) return;
      if (opened) {
        _feedbackController.clear();
      } else {
        _showMessage("Couldn't open an email app on this device.");
      }
    } catch (_) {
      if (mounted) _showMessage("Couldn't open an email app on this device.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Send feedback')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            Text('What works, what doesn\'t, what\'s next?',
                style: text.headlineLarge?.copyWith(height: 1.05)),
            const SizedBox(height: 8),
            Text(
                'Tell us what to fix, or what you would like AquaTrack to do next.',
                style:
                    text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
            const SizedBox(height: 20),
            TextField(
              controller: _feedbackController,
              minLines: 6,
              maxLines: 10,
              maxLength: 1000,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'YOUR MESSAGE',
                hintText: 'Type your feedback here...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Send',
              icon: Icons.send_rounded,
              onPressed: _submitFeedback,
            ),
            const SizedBox(height: 8),
            Text('This opens your email app with the message filled in.',
                textAlign: TextAlign.center,
                style:
                    text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}
