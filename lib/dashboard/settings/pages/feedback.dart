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
    final theme = Theme.of(context).brightness;
    return Scaffold(
      appBar: AppBar(title: const Text("Feedback")),
  backgroundColor: theme == Brightness.light ? Colors.white : Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "We'd love to hear your thoughts!",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _feedbackController,
              maxLines: 5,
              maxLength: 1000,
              decoration: InputDecoration(
                hintText: "Type your feedback here...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submitFeedback,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("Submit"),
            ),
          ],
        ),
      ),
    );
  }
}
