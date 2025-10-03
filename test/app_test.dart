import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mpepo_pos/main.dart';
import 'package:mpepo_pos/services/api_service.dart';
import 'package:mpepo_pos/services/storage_service.dart';

void main() {
  group('Mpepo POS App Tests', () {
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

      // Wait for the app to initialize
      await tester.pump(const Duration(seconds: 2));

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

    testWidgets('App shows login screen after initialization', (WidgetTester tester) async {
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

      // Wait for initialization
      await tester.pump(const Duration(seconds: 3));

      // Should show login screen
      expect(find.text('Login'), findsOneWidget);
    });

    testWidgets('Login form has required fields', (WidgetTester tester) async {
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

      // Wait for initialization
      await tester.pump(const Duration(seconds: 3));

      // Should show login form with required fields
      expect(find.byType(TextField), findsNWidgets(2)); // Username and password
      expect(find.byType(ElevatedButton), findsOneWidget); // Login button
    });

    testWidgets('Login form validation works', (WidgetTester tester) async {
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

      // Wait for initialization
      await tester.pump(const Duration(seconds: 3));

      // Try to submit empty form
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();
      
      // Should show validation errors
      expect(find.text('Please enter username'), findsOneWidget);
      expect(find.text('Please enter password'), findsOneWidget);
    });
  });
}
