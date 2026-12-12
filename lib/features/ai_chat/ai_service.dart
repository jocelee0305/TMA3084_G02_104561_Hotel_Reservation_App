import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

import 'dart:async';

import 'package:hotel_reservation_app/features/ai_chat/ai_exceptions.dart';

abstract class AiService {
  Future<String> ask(String message);
}

Future<String> buildHotelContext(FirebaseFirestore db) async {
  final hotels = await db.collection('hotels').get();
  final buf = StringBuffer();
  for (final h in hotels.docs) {
    final d = h.data();
    buf.writeln(
      'Hotel: ${d['name']} | City: ${d['city']} | '
      'From RM ${d['price'] ?? 'not listed'} per night | ${d['description']}',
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
      // Include the Firestore context fetch and model initialization in the
      // deadline too. Previously only sendMessage had a timeout, so setup
      // failures could leave the chat spinning indefinitely.
      final response = await _send(message)
          .timeout(const Duration(seconds: 30));
      final text = response.text?.trim() ?? '';
      if (text.isEmpty) throw AiException('No answer.');
      return text;
    } on TimeoutException {
      throw AiException('Timed out.');
    } on QuotaExceeded {
      throw RateLimitException();
    } on FirebaseAIException catch (e) {
      throw AiException(_friendlyFirebaseAiError(e));
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('Firestore read failed (${e.code}).');
      }
      throw AiException(_friendlyFirebaseError(e));
    }
  }

  Future<GenerateContentResponse> _send(String message) async {
    final chat = await _ensureChat();
    return chat.sendMessage(Content.text(message));
  }

  String _friendlyFirebaseAiError(FirebaseAIException error) {
    final detail = error.message.toLowerCase();
    if (detail.contains('quota') || detail.contains('429')) {
      return 'The AI assistant is busy. Please wait a moment and try again.';
    }
    if (detail.contains('api key') ||
        detail.contains('permission') ||
        detail.contains('403') ||
        detail.contains('401')) {
      return 'The AI assistant is not configured for this app yet. Please try again later.';
    }
    if (detail.contains('enable firebase ai logic')) {
      return 'Firebase AI is not enabled for this app yet. Enable Firebase AI Logic in the Firebase console, then try again.';
    }
    if (detail.contains('not found') || detail.contains('404')) {
      return 'The AI assistant is temporarily unavailable. Please try again later.';
    }
    return 'Could not get a response from the AI assistant. Check your connection and try again.';
  }

  String _friendlyFirebaseError(FirebaseException error) {
    final code = error.code.toLowerCase();
    if (code == 'permission-denied' || code == 'unauthorized') {
      return 'Hotel listings are blocked by Firestore read permissions. Please check the Firestore rules for the hotels collection.';
    }
    if (code == 'unavailable' || code == 'network-request-failed') {
      return 'The connection is unavailable. Check your internet and try again.';
    }
    return 'Firestore ${error.code}: '
        '${error.message ?? 'No error detail returned by Firebase.'}';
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
