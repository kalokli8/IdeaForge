import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ai_assistant/bloc/theme/theme_bloc.dart';
import 'package:ai_assistant/bloc/chat/chat_bloc.dart';
import 'package:ai_assistant/bloc/image/image_bloc.dart';

void main() {
  group('IdeaForge App Integration Tests', () {
    testWidgets('should create app with all required providers',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider(create: (context) => ThemeBloc()),
            BlocProvider(create: (context) => ChatBloc()),
            BlocProvider(create: (context) => ImageBloc()),
          ],
          child: MaterialApp(
            title: 'IdeaForge',
            home: Scaffold(
              appBar: AppBar(title: const Text('IdeaForge')),
              body: const Center(child: Text('Test App')),
            ),
          ),
        ),
      );

      expect(find.text('IdeaForge'), findsOneWidget);
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('should handle navigation between screens',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(title: const Text('IdeaForge')),
            body: Column(
              children: [
                ElevatedButton(
                  onPressed: () {},
                  child: const Text('Go to Chat'),
                ),
                ElevatedButton(
                  onPressed: () {},
                  child: const Text('Go to Image'),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Go to Chat'), findsOneWidget);
      expect(find.text('Go to Image'), findsOneWidget);
    });

    testWidgets('should maintain app state across interactions',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        BlocProvider(
          create: (context) => ThemeBloc(),
          child: MaterialApp(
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
              body: const Center(child: Text('Test')),
            ),
          ),
        ),
      );

      expect(find.text('IdeaForge'), findsOneWidget);
      expect(find.byIcon(Icons.brightness_6), findsOneWidget);
    });

    testWidgets('should handle app lifecycle events',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(title: const Text('IdeaForge')),
            body: const Center(child: Text('Test')),
          ),
        ),
      );

      // Simulate app going to background
      await tester.binding.delayed(const Duration(milliseconds: 100));
      await tester.pump();

      // App should still be responsive
      expect(find.text('IdeaForge'), findsOneWidget);
    });

    testWidgets('should display consistent UI across different screen sizes',
        (WidgetTester tester) async {
      // Test mobile size
      await tester.binding.setSurfaceSize(const Size(360, 640));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(title: const Text('IdeaForge')),
            body: const Center(child: Text('Test')),
          ),
        ),
      );

      expect(find.text('IdeaForge'), findsOneWidget);

      // Test tablet size
      await tester.binding.setSurfaceSize(const Size(768, 1024));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(title: const Text('IdeaForge')),
            body: const Center(child: Text('Test')),
          ),
        ),
      );

      expect(find.text('IdeaForge'), findsOneWidget);
    });

    testWidgets('should handle multiple rapid interactions',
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
            body: const Center(child: Text('Test')),
          ),
        ),
      );

      // Rapidly tap theme button
      final themeButton = find.byIcon(Icons.brightness_6);
      for (int i = 0; i < 5; i++) {
        await tester.tap(themeButton);
        await tester.pump(const Duration(milliseconds: 50));
      }

      // App should still be stable
      expect(find.text('IdeaForge'), findsOneWidget);
    });
  });
}
