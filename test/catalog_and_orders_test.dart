import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vitrine_app/app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late http.Response Function(http.Request) respond;

  setUpAll(() async {
    await Supabase.initialize(
      url: 'https://course.example',
      publishableKey: 'test-key',
      accessToken: () async => 'test-token',
      authOptions: const FlutterAuthClientOptions(
        persistSession: false,
        pkceAsyncStorage: _TestStorage(),
      ),
      httpClient: MockClient((request) async {
        final response = respond(request);
        return http.Response(
          response.body,
          response.statusCode,
          headers: response.headers,
          request: request,
        );
      }),
    );
  });
  tearDownAll(() => Supabase.instance.dispose());

  http.Response json(String body, [int status = 200]) => http.Response(
    body,
    status,
    headers: {'content-type': 'application/json'},
  );

  testWidgets('Storefront retry recovers after an API failure', (tester) async {
    var requests = 0;
    respond = (_) => ++requests == 1
        ? json('{"message":"Connection failed"}', 400)
        : json('[{"id":"store","name":"Volt Circuit Tech","is_active":true}]');

    await tester.pumpWidget(const MaterialApp(home: VitrineListScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Volt Circuit Tech'), findsOneWidget);
  });

  testWidgets('Orders refresh replaces the empty history', (tester) async {
    var requests = 0;
    respond = (_) => ++requests == 1
        ? json('[]')
        : json('[{"id":"NEW-ORDER","status":"Pending","total_amount":49}]');

    await tester.pumpWidget(const MaterialApp(home: OrdersScreen()));
    await tester.pumpAndSettle();
    expect(find.textContaining('No requests yet'), findsOneWidget);
    await tester.tap(find.byTooltip('Refresh'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Request #NEW-ORDE'), findsOneWidget);
  });

  testWidgets('Search retry restores filters and disallows invalid price', (
    tester,
  ) async {
    var online = false;
    respond = (request) {
      if (!online) return json('{"message":"Connection failed"}', 400);
      return switch (request.url.pathSegments.last) {
        'vitrines' => json('[{"name":"Volt Circuit Tech"}]'),
        'categories' => json('[{"id":"audio","name":"Wireless Audio"}]'),
        _ => json('[]'),
      };
    };

    await tester.pumpWidget(const MaterialApp(home: SearchScreen()));
    await tester.pumpAndSettle();
    online = true;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All categories'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wireless Audio').last);
    await tester.pumpAndSettle();

    final maxPrice = find.widgetWithText(TextFormField, 'Max price (SAR)');
    await tester.enterText(maxPrice, 'invalid');
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid price'), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Filters'));
    await tester.pumpAndSettle();
    expect(find.text('All categories'), findsOneWidget);
    expect(find.text('invalid'), findsNothing);
  });
}

class _TestStorage extends GotrueAsyncStorage {
  const _TestStorage();

  @override
  Future<String?> getItem({required String key}) async => null;

  @override
  Future<void> setItem({required String key, required String value}) async {}

  @override
  Future<void> removeItem({required String key}) async {}
}
