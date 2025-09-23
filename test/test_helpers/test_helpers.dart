import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ai_assistant/bloc/theme/theme_bloc.dart';
import 'package:ai_assistant/bloc/chat/chat_bloc.dart';
import 'package:ai_assistant/bloc/image/image_bloc.dart';

/// Test utilities and helpers for consistent test setup
class TestHelpers {
  /// Creates a simple test app with necessary providers
  static Widget createTestApp({
    required Widget child,
    List<BlocProvider>? additionalProviders,
  }) {
    final providers = [
      BlocProvider<ThemeBloc>(
        create: (context) => ThemeBloc(),
      ),
      if (additionalProviders != null) ...additionalProviders,
    ];

    return MultiBlocProvider(
      providers: providers,
      child: MaterialApp(
        title: 'IdeaForge Test',
        debugShowCheckedModeBanner: false,
        home: child,
      ),
    );
  }

  /// Creates a test app with chat bloc
  static Widget createTestAppWithChat({
    required Widget child,
    ChatBloc? chatBloc,
  }) {
    return createTestApp(
      additionalProviders: [
        BlocProvider<ChatBloc>(
          create: (context) => chatBloc ?? ChatBloc(),
        ),
      ],
      child: child,
    );
  }

  /// Creates a test app with image bloc
  static Widget createTestAppWithImage({
    required Widget child,
    ImageBloc? imageBloc,
  }) {
    return createTestApp(
      additionalProviders: [
        BlocProvider<ImageBloc>(
          create: (context) => imageBloc ?? ImageBloc(),
        ),
      ],
      child: child,
    );
  }

  /// Waits for async operations to complete
  static Future<void> waitForAsync(WidgetTester tester) async {
    await tester.pumpAndSettle();
  }

  /// Finds widget by type and verifies it exists
  static void expectWidgetExists<T extends Widget>(WidgetTester tester) {
    expect(find.byType(T), findsOneWidget);
  }

  /// Finds widget by type and verifies it doesn't exist
  static void expectWidgetNotExists<T extends Widget>(WidgetTester tester) {
    expect(find.byType(T), findsNothing);
  }

  /// Verifies text exists in the widget tree
  static void expectTextExists(WidgetTester tester, String text) {
    expect(find.text(text), findsOneWidget);
  }

  /// Verifies text doesn't exist in the widget tree
  static void expectTextNotExists(WidgetTester tester, String text) {
    expect(find.text(text), findsNothing);
  }

  /// Taps a widget and waits for animations
  static Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Enters text into a text field
  static Future<void> enterText(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextFormField), text);
    await tester.pump();
  }

  /// Creates a simple mock home screen for testing
  static Widget createMockHomeScreen() {
    return Scaffold(
      appBar: AppBar(title: const Text('IdeaForge')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('AI ChatBot'),
            Text('AI Image Generator'),
          ],
        ),
      ),
    );
  }

  /// Creates a simple mock chat screen for testing
  static Widget createMockChatScreen() {
    return Scaffold(
      appBar: AppBar(title: const Text('IdeaForge')),
      body: const Center(
        child: Column(
          children: [
            Text('Chat Interface'),
            TextField(
                decoration: InputDecoration(hintText: 'Type your message...')),
          ],
        ),
      ),
    );
  }

  /// Creates a simple mock image screen for testing
  static Widget createMockImageScreen() {
    return Scaffold(
      appBar: AppBar(title: const Text('IdeaForge')),
      body: const Center(
        child: Column(
          children: [
            Text('Image Generation Interface'),
            TextField(
                decoration: InputDecoration(hintText: 'Enter image prompt...')),
          ],
        ),
      ),
    );
  }
}
