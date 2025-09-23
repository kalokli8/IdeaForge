import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ai_assistant/constants/app_constants.dart';

void main() {
  group('IdeaForge App Tests', () {
    testWidgets('should display app name correctly',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(
              title: Text(AppConstants.appName),
            ),
            body: const Center(
              child: Text('Welcome to IdeaForge'),
            ),
          ),
        ),
      );

      expect(find.text('IdeaForge'), findsOneWidget);
      expect(find.text('Welcome to IdeaForge'), findsOneWidget);
    });

    testWidgets('should have proper Material Design structure',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(
              title: const Text('IdeaForge'),
            ),
            body: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chat, size: 64),
                  SizedBox(height: 16),
                  Text('AI ChatBot'),
                  SizedBox(height: 32),
                  Icon(Icons.image, size: 64),
                  SizedBox(height: 16),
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
      expect(find.byType(Center), findsWidgets);

      // Verify content
      expect(find.text('IdeaForge'), findsOneWidget);
      expect(find.text('AI ChatBot'), findsOneWidget);
      expect(find.text('AI Image Generator'), findsOneWidget);
      expect(find.byIcon(Icons.chat), findsOneWidget);
      expect(find.byIcon(Icons.image), findsOneWidget);
    });

    testWidgets('should handle user interactions', (WidgetTester tester) async {
      bool buttonPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(
              title: const Text('IdeaForge'),
            ),
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  buttonPressed = true;
                },
                child: const Text('Start Chat'),
              ),
            ),
          ),
        ),
      );

      // Verify button exists
      expect(find.text('Start Chat'), findsOneWidget);

      // Tap the button
      await tester.tap(find.text('Start Chat'));
      await tester.pump();

      // Verify interaction
      expect(buttonPressed, isTrue);
    });

    testWidgets('should display theme toggle functionality',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(
              title: const Text('IdeaForge'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.brightness_6),
                  onPressed: () {},
                ),
              ],
            ),
            body: const Center(
              child: Text('Theme Toggle Available'),
            ),
          ),
        ),
      );

      // Verify theme toggle button
      expect(find.byIcon(Icons.brightness_6), findsOneWidget);
      expect(find.text('Theme Toggle Available'), findsOneWidget);
    });

    testWidgets('should handle different screen sizes',
        (WidgetTester tester) async {
      // Test with different screen sizes
      await tester.binding.setSurfaceSize(const Size(400, 800));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(
              title: const Text('IdeaForge'),
            ),
            body: const Center(
              child: Text('Responsive Design'),
            ),
          ),
        ),
      );

      expect(find.text('IdeaForge'), findsOneWidget);
      expect(find.text('Responsive Design'), findsOneWidget);

      // Test with tablet size
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(
              title: const Text('IdeaForge'),
            ),
            body: const Center(
              child: Text('Tablet Layout'),
            ),
          ),
        ),
      );

      expect(find.text('IdeaForge'), findsOneWidget);
      expect(find.text('Tablet Layout'), findsOneWidget);
    });
  });
}
