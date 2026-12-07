import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/ai_assistant_page.dart';
import 'package:hotel_reservation_app/ai_service.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('AI assistant shows the reply', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: AiAssistantPage(service: FakeAiService())),
    );

    await tester.enterText(find.byType(TextField), 'Hi');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    expect(find.text('Fake answer: Hi'), findsOneWidget);
  });
}
