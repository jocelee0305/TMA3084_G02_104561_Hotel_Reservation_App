import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_ai/firebase_ai.dart';

import 'dart:async';

import 'ai_exceptions.dart';

abstract class AiService {
  Future<String> ask(String message);
}

/// Reads hotels and their rooms from Firestore and turns them into plain text
/// that is given to the model as its only source of hotel information.
Future<String> buildHotelContext(FirebaseFirestore db) async {
  final hotels = await db.collection('hotels').get();
  final buf = StringBuffer();
  for (final h in hotels.docs) {
    final d = h.data();
    buf.writeln(
      'Hotel: ${d['name']} | City: ${d['city']} | ${d['description']}',
    );
    final rooms = await h.reference.collection('rooms').get();
    for (final r in rooms.docs) {
      final x = r.data();
      buf.writeln(
        '  Room: ${x['type']} | RM ${x['pricePerNight']} per night | '
        'up to ${x['capacity']} guests | ${x['description']}',
      );
    }
  }
  return buf.toString();
}

class FirebaseAiService implements AiService {
  FirebaseAiService({this.firestore});

  final FirebaseFirestore? firestore;
  ChatSession? _chat;

  Future<ChatSession> _ensureChat() async {
    final existing = _chat;
    if (existing != null) return existing;

    final data = firestore == null ? '' : await buildHotelContext(firestore!);
    final model = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-3.5-flash-lite',
      systemInstruction: Content.system(
        'You are a friendly assistant for the Verda app in Malaysia. '
        'Help users with hotel questions, room types and travel tips. '
        'Only recommend hotels, room types, prices, availability and other '
        'hotel details that appear in the HOTEL DATA below, which comes from '
        'the app database. '
        'Never invent, assume or provide hotel information that is not in '
        'the HOTEL DATA. '
        'If the requested information is not in the HOTEL DATA, politely tell '
        'the user that the information is currently unavailable. '
        'For general travel tips, you may give helpful suggestions without '
        'claiming they come from the database. '
        'Always write prices in Malaysian Ringgit, for example "RM 120". '
        'Keep answers under 80 words.\n\n'
        'HOTEL DATA:\n$data',
      ),
    );
    return _chat = model.startChat();
  }

  @override
  Future<String> ask(String message) async {
    try {
      final chat = await _ensureChat();
      final response = await chat
          .sendMessage(Content.text(message))
          .timeout(const Duration(seconds: 20));
      final text = response.text?.trim() ?? '';
      if (text.isEmpty) throw AiException('No answer.');
      return text;
    } on TimeoutException {
      throw AiException('Timed out.');
    } on QuotaExceeded {
      throw RateLimitException();
    } on FirebaseAIException catch (e) {
      throw AiException(e.message);
    }
  }
}

class FakeAiService implements AiService {
  FakeAiService({this.reply, this.error});

  final String? reply;
  final Object? error;

  @override
  Future<String> ask(String message) async {
    if (error != null) throw error!;
    return reply ?? 'Fake answer: $message';
  }
}