import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:queue_virtuelle/app.dart';

void main() {
  testWidgets('Application démarre correctement', (final WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: QueueVirtuelleApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Queue Virtuelle'), findsOneWidget);
  });
}
