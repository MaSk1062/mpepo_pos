import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mpepo_pos/main.dart';
import 'package:mpepo_pos/services/api_service.dart';
import 'package:mpepo_pos/services/storage_service.dart';

void main() {
  group('Mpepo POS App Tests', () {
    testWidgets('App starts with splash screen', (WidgetTester tester) async {
      // Mock SharedPreferences
      SharedPreferences.setMockInitialValues({});
      
      // Create real services for testing
      final storageService = StorageService(await SharedPreferences.getInstance());
      final apiService = ApiService();
      
      // Build our app and trigger a frame
      await tester.pumpWidget(MyApp(
        storageService: storageService,
        apiService: apiService,
      ));

      // Wait for the app to initialize (with timeout)
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Verify that the splash screen is displayed
      expect(find.text('Mpepo Kitchen'), findsOneWidget);
    });

    testWidgets('App shows loading indicator during initialization', (WidgetTester tester) async {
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
      
      // Wait for initialization (with timeout)
      await tester.pumpAndSettle(const Duration(seconds: 5));
      
      // Should navigate to login screen after loading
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

      // Wait for initialization (with timeout)
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Should show login form
      expect(find.text('Login'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2)); // Username and password fields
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

      // Wait for initialization (with timeout)
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Find login form
      expect(find.text('Login'), findsOneWidget);
      
      // Try to submit empty form
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();
      
      // Should show validation errors
      expect(find.text('Please enter username'), findsOneWidget);
      expect(find.text('Please enter password'), findsOneWidget);
    });

    testWidgets('App handles network errors gracefully', (WidgetTester tester) async {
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

      // Wait for initialization (with timeout)
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Fill login form with invalid credentials
      await tester.enterText(find.byType(TextField).first, 'invalid');
      await tester.enterText(find.byType(TextField).last, 'invalid');
      
      // Submit login
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle(const Duration(seconds: 10));

      // Should show error message
      expect(find.text('Invalid username or password'), findsOneWidget);
    });
  });
}