import 'package:firebase_ai/firebase_ai.dart';

abstract class AiService {
  Future<String> ask(String message);
}

class FirebaseAiService implements AiService {
  FirebaseAiService() {
    final model = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-3.5-flash-lite',
      systemInstruction: Content.system(
        'You are a friendly assistant for the Verda app in Malaysia. '
        'Help with hotel questions, room types and travel tips. '
        'Always write prices in Malaysian Ringgit using the format "RM 120", '
        'Keep answers under 80 words.',
      ),
    );
    _chat = model.startChat();
  }

  late final ChatSession _chat;

  @override
  Future<String> ask(String message) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final response = await _chat
            .sendMessage(Content.text(message))
            .timeout(const Duration(seconds: 20));
        final text = response.text?.trim() ?? '';
        if (text.isEmpty) return 'Sorry, I could not answer that.';
        return text;
      } catch (e) {
        if (attempt == 1) {
          return 'The AI service is busy right now. Please try again in a moment.';
        }
        await Future.delayed(const Duration(seconds: 2));
      }
    }
    return 'The AI service is busy right now. Please try again in a moment.';
  }
}

class FakeAiService implements AiService {
  @override
  Future<String> ask(String message) async => 'Fake answer: $message';
}
