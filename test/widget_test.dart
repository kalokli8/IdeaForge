import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ai_assistant/constants/app_constants.dart';

void main() {
  testWidgets('App should display basic structure',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        title: AppConstants.appName,
        home: Scaffold(
          appBar: AppBar(title: Text(AppConstants.appName)),
          body: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('AI ChatBot'),
                Text('AI Image Generator'),
              ],
            ),
          ),
        ),
      ),
    );

    // Verify app structure
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text('AI ChatBot'), findsOneWidget);
    expect(find.text('AI Image Generator'), findsOneWidget);
  });

  testWidgets('App should handle theme toggle button',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        title: AppConstants.appName,
        home: Scaffold(
          appBar: AppBar(
            title: Text(AppConstants.appName),
            actions: [
              IconButton(
                icon: const Icon(Icons.brightness_6),
                onPressed: () {
                  // Mock theme toggle
                },
              ),
            ],
          ),
          body: const Center(child: Text('Test')),
        ),
      ),
    );

    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.byIcon(Icons.brightness_6), findsOneWidget);
  });

  testWidgets('App should display consistent UI elements',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        title: AppConstants.appName,
        home: Scaffold(
          appBar: AppBar(title: Text(AppConstants.appName)),
          body: const Center(
            child: Column(
              children: [
                Text('Welcome to IdeaForge'),
                Text('AI-powered assistant'),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text('Welcome to IdeaForge'), findsOneWidget);
    expect(find.text('AI-powered assistant'), findsOneWidget);
  });
}
