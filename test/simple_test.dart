import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Basic Flutter Tests', () {
    testWidgets('Basic widget test', (WidgetTester tester) async {
      // Create a simple widget
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(title: const Text('Test App')),
            body: const Center(
              child: Text('Hello World'),
            ),
          ),
        ),
      );

      // Verify the widget is displayed
      expect(find.text('Test App'), findsOneWidget);
      expect(find.text('Hello World'), findsOneWidget);
    });

    testWidgets('Button tap test', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {},
                child: const Text('Test Button'),
              ),
            ),
          ),
        ),
      );

      // Verify button exists
      expect(find.text('Test Button'), findsOneWidget);
      
      // Tap the button
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();
      
      // Button should still be there
      expect(find.text('Test Button'), findsOneWidget);
    });

    testWidgets('Form validation test', (WidgetTester tester) async {
      final formKey = GlobalKey<FormState>();
      String? username;
      String? password;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: Column(
                children: [
                  TextFormField(
                    onSaved: (value) => username = value,
                    validator: (value) => value?.isEmpty == true ? 'Required' : null,
                    decoration: const InputDecoration(labelText: 'Username'),
                  ),
                  TextFormField(
                    onSaved: (value) => password = value,
                    validator: (value) => value?.isEmpty == true ? 'Required' : null,
                    decoration: const InputDecoration(labelText: 'Password'),
                  ),
                  ElevatedButton(
                    onPressed: () => formKey.currentState?.validate(),
                    child: const Text('Submit'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      // Try to submit empty form
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();
      
      // Should show validation errors
      expect(find.text('Required'), findsNWidgets(2));
    });
  });
}
