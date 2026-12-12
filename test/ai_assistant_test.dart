import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/features/ai_chat/ai_assistant_page.dart';
import 'package:hotel_reservation_app/features/ai_chat/ai_exceptions.dart';
import 'package:hotel_reservation_app/features/ai_chat/ai_service.dart';
import 'package:material_ui/material_ui.dart';

/// Fails on the first call, then answers normally.
class FlakyAiService implements AiService {
  int calls = 0;

  @override
  Future<String> ask(String message) async {
    calls++;
    if (calls == 1) throw AiException('Timed out.');
    return 'Recovered answer';
  }
}

Future<void> ask(WidgetTester tester, AiService service) async {
  await tester.pumpWidget(MaterialApp(home: AiAssistantPage(service: service)));
  await tester.enterText(find.byType(TextField), 'Hi');
  await tester.tap(find.byIcon(Icons.send));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('success: shows the answer', (tester) async {
    await ask(tester, FakeAiService(reply: 'Hello from AI'));
    expect(find.text('Hello from AI'), findsOneWidget);
  });

  testWidgets('error: shows the error message', (tester) async {
    await ask(tester, FakeAiService(error: AiException('Server error.')));
    expect(find.text('Server error.'), findsOneWidget);
  });

  testWidgets('timeout: shows the timed out message', (tester) async {
    await ask(tester, FakeAiService(error: AiException('Timed out.')));
    expect(find.text('Timed out.'), findsOneWidget);
  });

  testWidgets('unknown error: shows a helpful message, no crash', (
    tester,
  ) async {
    await ask(tester, FakeAiService(error: StateError('boom')));
    expect(
      find.text('Could not get a reply. Check your connection and try again.'),
      findsOneWidget,
    );
  });

  testWidgets('error state shows a Try again button', (tester) async {
    await ask(tester, FakeAiService(error: AiException('Timed out.')));
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('Try again asks again and shows the answer', (tester) async {
    final service = FlakyAiService();
    await ask(tester, service);
    expect(find.text('Timed out.'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Recovered answer'), findsOneWidget);
    expect(find.text('Timed out.'), findsNothing);
    expect(service.calls, 2);
  });
}
