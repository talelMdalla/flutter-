// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:khedma_tn/screens/login_screen.dart'; // Import pour tester LoginScreen

void main() {
  testWidgets('LoginScreen displays correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const MaterialApp(
        home: LoginScreen(), // Test direct du LoginScreen
      ),
    );

    // Verify that the login screen starts correctly.
    expect(find.text('Connectez-vous'), findsOneWidget); // Titre du login
    expect(find.text('Email'), findsOneWidget); // Label du champ email
    expect(find.byIcon(Icons.email_outlined), findsOneWidget); // Icône email
    expect(find.text('Se connecter'), findsOneWidget); // Bouton se connecter
    expect(find.text('Créer un compte'), findsOneWidget); // Bouton créer compte
  });
}
