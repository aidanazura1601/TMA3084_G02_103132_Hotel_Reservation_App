import 'package:flutter/material.dart';

import 'brand.dart';
import 'services/ai_service.dart';

/// The four states of every AI request (Lesson 09, slide 47).
enum AiStatus { empty, loading, success, error }

/// Ask the Seaview assistant a question.
class AiPage extends StatefulWidget {
  const AiPage({super.key, required this.service});

  final AiService service;

  @override
  State<AiPage> createState() => _AiPageState();
}

class _AiPageState extends State<AiPage> {
  static const suggestions = [
    'Which hotel is closest to UNIMAS?',
    'Plan a 2-day trip in Kuching',
    'What should I pack for Sarawak?',
  ];

  final _prompt = TextEditingController();
  AiStatus _status = AiStatus.empty;
  String _answer = '';
  String _error = '';

  @override
  void dispose() {
    _prompt.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final question = _prompt.text.trim();
    if (question.isEmpty) {
      _fail('Type a question first.');
      return;
    }
    setState(() => _status = AiStatus.loading);
    try {
      final answer = await widget.service.ask(question);
      if (!mounted) return;
      setState(() {
        _answer = answer;
        _status = AiStatus.success;
      });
    } on AiException catch (e) {
      _fail(e.message);
    } catch (_) {
      _fail('Something went wrong.');
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _error = message;
      _status = AiStatus.error;
    });
  }

  Widget _body() => switch (_status) {
    AiStatus.empty => const _Hint(
      icon: Icons.smart_toy,
      text: 'Ask a question to begin.',
    ),
    AiStatus.loading => const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularProgressIndicator(),
        SizedBox(height: 12),
        Text('Thinking...'),
      ],
    ),
    AiStatus.success => Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SelectableText(_answer),
      ),
    ),
    AiStatus.error => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.cloud_off, color: Theme.of(context).colorScheme.error),
        const SizedBox(height: 8),
        Text(_error, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: _ask,
          icon: const Icon(Icons.refresh),
          label: const Text('Try again'),
        ),
      ],
    ),
  };

  @override
  Widget build(BuildContext context) {
    final loading = _status == AiStatus.loading;
    return Scaffold(
      appBar: brandAppBar('Ask AI'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _prompt,
            minLines: 1,
            maxLines: 3,
            decoration: brandInput('Your question', Icons.chat_bubble_outline),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final text in suggestions)
                ActionChip(
                  label: Text(text),
                  onPressed: loading ? null : () => _prompt.text = text,
                ),
            ],
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: loading ? null : _ask,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            icon: const Icon(Icons.send),
            label: const Text('Ask'),
          ),
          const SizedBox(height: 24),
          Center(child: _body()),
          const SizedBox(height: 16),
          const Text(
            'Answers come from Gemini through Firebase AI Logic. '
            'Check important details with the hotel.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 48, color: brandBrown),
      const SizedBox(height: 8),
      Text(text),
    ],
  );
}
