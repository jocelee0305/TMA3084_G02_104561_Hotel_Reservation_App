import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import 'package:hotel_reservation_app/features/ai_chat/ai_exceptions.dart';
import 'package:hotel_reservation_app/features/ai_chat/ai_service.dart';
import 'package:hotel_reservation_app/features/ai_chat/with_backoff.dart';

enum AiStatus { empty, loading, success, error }

class AiAssistantPage extends StatefulWidget {
  const AiAssistantPage({super.key, this.service});

  final AiService? service;

  @override
  State<AiAssistantPage> createState() => _AiAssistantPageState();
}

class _AiAssistantPageState extends State<AiAssistantPage> {
  final _controller = TextEditingController();
  final List<({String text, bool isUser})> _messages = [];
  AiStatus _status = AiStatus.empty;
  String _error = '';
  String _lastPrompt = '';

  late final AiService _service =
      widget.service ??
      FirebaseAiService(firestore: FirebaseFirestore.instance);

  Future<void> _ask([String? retryText]) async {
    final isRetry = retryText != null;
    final text = (retryText ?? _controller.text).trim();
    if (text.isEmpty || _status == AiStatus.loading) return;
    _lastPrompt = text;
    setState(() {
      if (!isRetry) {
        _messages.add((text: text, isUser: true));
        _controller.clear();
      }
      _error = '';
      _status = AiStatus.loading;
    });
    try {
      final answer = await withBackoff(() => _service.ask(text));
      if (!mounted) return;
      setState(() {
        _messages.add((text: answer, isUser: false));
        _status = AiStatus.success;
      });
    } on AiException catch (e) {
      _fail(e.message);
    } catch (error, stackTrace) {
      // Keep details in the development console while showing a useful,
      // non-technical message in the chat.
      debugPrint('AI chat request failed: $error\n$stackTrace');
      _fail('Could not get a reply. Check your connection and try again.');
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _error = message;
      _status = AiStatus.error;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _errorView(ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Text(
            _error,
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.error),
          ),
          TextButton(
            onPressed: () => _ask(_lastPrompt),
            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (_messages.isEmpty) {
      return const Center(
        child: Text('Ask me about hotels, rooms or travel tips'),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        for (final m in _messages)
          Align(
            alignment: m.isUser ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.all(12),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              decoration: BoxDecoration(
                color: m.isUser
                    ? scheme.primaryContainer
                    : scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(m.text),
            ),
          ),
        if (_status == AiStatus.loading)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (_status == AiStatus.error) _errorView(scheme),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Assistant')),
      body: Column(
        children: [
          Expanded(child: _body(context)),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onSubmitted: (_) => _ask(),
                    decoration: const InputDecoration(
                      hintText: 'Type your question',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _status == AiStatus.loading ? null : () => _ask(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
