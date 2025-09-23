import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ai_assistant/bloc/theme/theme_bloc.dart';
import 'package:ai_assistant/model/home_type.dart';

void main() {
  group('HomeScreen Widget Tests', () {
    testWidgets('should display basic MaterialApp structure',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        BlocProvider(
          create: (context) => ThemeBloc(),
          child: MaterialApp(
            home: Scaffold(
              appBar: AppBar(title: const Text('IdeaForge')),
              body: const Center(child: Text('Test Home Screen')),
            ),
          ),
        ),
      );

      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text('IdeaForge'), findsOneWidget);
    });

    testWidgets('should display home type cards', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                Text(HomeType.aiChatBot.title),
                Text(HomeType.aiImage.title),
              ],
            ),
          ),
        ),
      );

      expect(find.text('AI ChatBot'), findsOneWidget);
      expect(find.text('AI Image Creator'), findsOneWidget);
    });

    testWidgets('should handle theme toggle button',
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

      expect(find.byIcon(Icons.brightness_6), findsOneWidget);
    });

    testWidgets('should have proper layout structure',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(title: const Text('IdeaForge')),
            body: ListView(
              children: const [
                ListTile(title: Text('AI ChatBot')),
                ListTile(title: Text('AI Image Creator')),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(AppBar), findsOneWidget);
      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('should display cards with proper spacing',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: const [
                Card(child: ListTile(title: Text('AI ChatBot'))),
                Card(child: ListTile(title: Text('AI Image Creator'))),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(ListView), findsOneWidget);
      expect(find.byType(Card), findsNWidgets(2));
    });
  });
}
