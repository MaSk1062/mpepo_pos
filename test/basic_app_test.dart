import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mpepo_pos/main.dart';
import 'package:mpepo_pos/services/api_service.dart';
import 'package:mpepo_pos/services/storage_service.dart';

void main() {
  group('Mpepo POS Basic Tests', () {
    testWidgets('App initializes without crashing', (WidgetTester tester) async {
      // Mock SharedPreferences
      SharedPreferences.setMockInitialValues({});
      
      // Create real services for testing
      final storageService = StorageService(await SharedPreferences.getInstance());
      final apiService = ApiService();
      
      // Build our app
      await tester.pumpWidget(MyApp(
        storageService: storageService,
        apiService: apiService,
      ));

      // App should not crash and should show some UI
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('Splash screen shows loading indicator', (WidgetTester tester) async {
      // Mock SharedPreferences
      SharedPreferences.setMockInitialValues({});
      
      // Create real services for testing
      final storageService = StorageService(await SharedPreferences.getInstance());
      final apiService = ApiService();
      
      // Build our app
      await tester.pumpWidget(MyApp(
        storageService: storageService,
        apiService: apiService,
      ));

      // Should show loading indicator initially
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('App shows splash screen text', (WidgetTester tester) async {
      // Mock SharedPreferences
      SharedPreferences.setMockInitialValues({});
      
      // Create real services for testing
      final storageService = StorageService(await SharedPreferences.getInstance());
      final apiService = ApiService();
      
      // Build our app
      await tester.pumpWidget(MyApp(
        storageService: storageService,
        apiService: apiService,
      ));

      // Should show splash screen text
      expect(find.text('Mpepo Kitchen'), findsOneWidget);
    });

    testWidgets('App has proper structure', (WidgetTester tester) async {
      // Mock SharedPreferences
      SharedPreferences.setMockInitialValues({});
      
      // Create real services for testing
      final storageService = StorageService(await SharedPreferences.getInstance());
      final apiService = ApiService();
      
      // Build our app
      await tester.pumpWidget(MyApp(
        storageService: storageService,
        apiService: apiService,
      ));

      // App should have proper structure
      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });
  });
}
