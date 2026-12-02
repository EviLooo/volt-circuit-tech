import 'package:flutter_test/flutter_test.dart';
import 'package:vitrine_app/main.dart' as app;

void main() {
  testWidgets('Explains how to configure a fresh checkout', (tester) async {
    await app.main();
    await tester.pumpAndSettle();
    expect(find.textContaining('local.supabase.json'), findsOneWidget);
  });
}
