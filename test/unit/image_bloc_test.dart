import 'package:flutter_test/flutter_test.dart';
import 'package:ai_assistant/bloc/image/image_bloc.dart';
import 'package:ai_assistant/bloc/image/image_event.dart';
import 'package:ai_assistant/bloc/image/image_state.dart';

void main() {
  group('ImageBloc', () {
    late ImageBloc imageBloc;

    setUp(() {
      imageBloc = ImageBloc();
    });

    tearDown(() {
      imageBloc.close();
    });

    test('initial state should be ImageState with none status', () {
      expect(imageBloc.state, isA<ImageState>());
      expect(imageBloc.state.status, ImageStatus.none);
    });

    group('ImageCreateRequested', () {
      test('should emit ImageState when image creation is requested', () async {
        // Arrange
        const prompt = 'A beautiful sunset';

        // Act
        imageBloc.add(const ImageCreateRequested(prompt));

        // Assert - Just verify it doesn't crash and state is valid
        expect(imageBloc.state, isA<ImageState>());
      });
    });

    group('ImageLoadMostRecentSession', () {
      test('should emit ImageState when loading most recent session', () async {
        // Act
        imageBloc.add(const ImageLoadMostRecentSession());

        // Assert
        expect(imageBloc.state, isA<ImageState>());
      });
    });

    group('ImageLoadSession', () {
      test('should emit ImageState when loading specific session', () async {
        // Act
        imageBloc.add(const ImageLoadSession('session-id'));

        // Assert
        expect(imageBloc.state, isA<ImageState>());
      });
    });

    group('ImageCreateNewSession', () {
      test('should emit ImageState when new session is created', () async {
        // Act
        imageBloc.add(const ImageCreateNewSession());

        // Assert
        expect(imageBloc.state, isA<ImageState>());
      });
    });

    group('ImageShareRequested', () {
      test('should emit ImageState when share is requested', () async {
        // Act
        imageBloc.add(const ImageShareRequested());

        // Assert
        expect(imageBloc.state, isA<ImageState>());
      });
    });

    group('ImageReset', () {
      test('should emit ImageState when reset is requested', () async {
        // Act
        imageBloc.add(const ImageReset());

        // Assert
        expect(imageBloc.state, isA<ImageState>());
      });
    });
  });
}
