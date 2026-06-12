import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:new_flutter_test/main.dart';

void main() {
  testWidgets('HospitOS App smokescreen test - initialization', (WidgetTester tester) async {
    // 1. Wrap your widget in a ProviderScope just like in main.dart 
    // to prevent Riverpod errors.
    await tester.pumpWidget(
      const ProviderScope(
        child: HospitOS(),
      ),
    );

    // 2. Because GoRouter/routing initializes asynchronously, 
    // pumpAndSettle waits for all animations and routing to finish.
    await tester.pumpAndSettle();

    // 3. Verify that your app actually loads its initial screen.
    // Replace 'HospitOS' with text that actually exists on your initial landing page.
    expect(find.text('HospitOS'), findsOneWidget); 
  });
}