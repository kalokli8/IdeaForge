import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:gallery_saver_updated/gallery_saver.dart';
import 'package:http/http.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../helper/error_handler.dart';
import '../../apis/apis.dart';
import '../../services/image_storage_service.dart';
import 'image_event.dart';
import 'image_state.dart';

class ImageBloc extends Bloc<ImageEvent, ImageState> {
  final TextEditingController textController = TextEditingController();
  final FocusNode textFieldFocusNode = FocusNode();

  ImageBloc() : super(const ImageState()) {
    on<ImageCreateRequested>(_onCreateRequested);
    on<ImageSearchRequested>(_onSearchRequested);
    on<ImageDownloadRequested>(_onDownloadRequested);
    on<ImageShareRequested>(_onShareRequested);
    on<ImageUrlChanged>(_onUrlChanged);
    on<ImageReset>(_onReset);
    on<ImageDownloadCompleted>(_onDownloadCompleted);
    on<ImageShareCompleted>(_onShareCompleted);
    on<ImageLoadMostRecentSession>(_onLoadMostRecentSession);
    on<ImageLoadSession>(_onLoadSession);
    on<ImageCreateNewSession>(_onCreateNewSession);
  }

  Future<void> _onCreateRequested(
      ImageCreateRequested event, Emitter<ImageState> emit) async {
    if (event.prompt.trim().isEmpty) {
      // Validation should be handled in UI layer
      return;
    }

    emit(state.copyWith(
      status: ImageStatus.loading,
      currentPrompt: event.prompt,
    ));

    try {
      // Use Grok Image Generation API
      final imageUrl = await APIs.generateImageFromGrok(event.prompt);

      // Create and save image session
      final imageSession = ImageStorageService.createNewImageSession(
        event.prompt,
        imageUrl,
      );
      await ImageStorageService.saveImageSession(imageSession);

      emit(state.copyWith(
        status: ImageStatus.complete,
        url: imageUrl,
        currentSessionId: imageSession.id,
        currentPrompt: event.prompt,
      ));
    } catch (error) {
      final errorMessage = ErrorHandler.handleApiError(error,
          context: 'ImageBloc._onCreateRequested');
      emit(state.copyWith(
        status: ImageStatus.error,
        errorMessage: errorMessage,
      ));
    }
  }

  Future<void> _onSearchRequested(
      ImageSearchRequested event, Emitter<ImageState> emit) async {
    if (event.prompt.trim().isEmpty) {
      // Validation should be handled in UI layer
      return;
    }

    emit(state.copyWith(status: ImageStatus.loading));

    try {
      // COMMENTED OUT API CALL FOR TESTING
      // final imageList = await APIs.searchAiImages(event.prompt);

      // TEST DATA RESPONSE
      await Future.delayed(const Duration(seconds: 2)); // Simulate API delay
      final imageList = [
        "https://picsum.photos/512/512?random=1",
        "https://picsum.photos/512/512?random=2",
        "https://picsum.photos/512/512?random=3",
        "https://picsum.photos/512/512?random=4",
      ];

      if (imageList.isEmpty) {
        emit(state.copyWith(
          status: ImageStatus.error,
          errorMessage: 'No images found. Please try again.',
        ));
        return;
      }

      emit(state.copyWith(
        status: ImageStatus.complete,
        url: imageList.first,
        imageList: imageList,
      ));
    } catch (error) {
      final errorMessage = ErrorHandler.handleApiError(error,
          context: 'ImageBloc._onSearchRequested');
      emit(state.copyWith(
        status: ImageStatus.error,
        errorMessage: errorMessage,
      ));
    }
  }

  Future<void> _onDownloadRequested(
      ImageDownloadRequested event, Emitter<ImageState> emit) async {
    if (state.url.isEmpty) {
      return;
    }
    emit(state.copyWith(status: ImageStatus.downloading));

    try {
      final bytes = (await get(Uri.parse(state.url))).bodyBytes;

      final dir = await getTemporaryDirectory();
      final file = await File('${dir.path}/ai_image.png').writeAsBytes(bytes);

      await GallerySaver.saveImage(file.path, albumName: 'AI Generated Images');

      emit(state.copyWith(status: ImageStatus.complete));
    } catch (error) {
      final errorMessage = ErrorHandler.handleApiError(error,
          context: 'ImageBloc._onDownloadRequested');
      emit(state.copyWith(
        status: ImageStatus.error,
        errorMessage: errorMessage,
      ));
    }
  }

  Future<void> _onShareRequested(
      ImageShareRequested event, Emitter<ImageState> emit) async {
    if (state.url.isEmpty) {
      return;
    }
    emit(state.copyWith(status: ImageStatus.sharing));

    try {
      final bytes = (await get(Uri.parse(state.url))).bodyBytes;

      final dir = await getTemporaryDirectory();
      final file =
          await File('${dir.path}/ai_image_share.png').writeAsBytes(bytes);

      final result = await Share.shareXFiles([XFile(file.path)],
          text: 'Check out this Amazing Image created by AI Assistant App');

      // Only show success if user actually shared something
      if (result.status == ShareResultStatus.success) {
        emit(state.copyWith(status: ImageStatus.complete));
      } else {
        // Don't show success message if user cancelled
        emit(state.copyWith(
            status: ImageStatus.complete, showSuccessMessage: false));
      }
    } catch (error) {
      final errorMessage = ErrorHandler.handleApiError(error,
          context: 'ImageBloc._onShareRequested');
      emit(state.copyWith(
        status: ImageStatus.error,
        errorMessage: errorMessage,
      ));
    }
  }

  void _onUrlChanged(ImageUrlChanged event, Emitter<ImageState> emit) {
    emit(state.copyWith(url: event.url));
  }

  void _onReset(ImageReset event, Emitter<ImageState> emit) {
    emit(const ImageState());
  }

  void _onDownloadCompleted(
      ImageDownloadCompleted event, Emitter<ImageState> emit) {
    emit(state.copyWith(status: ImageStatus.complete));
  }

  void _onShareCompleted(ImageShareCompleted event, Emitter<ImageState> emit) {
    emit(state.copyWith(status: ImageStatus.complete));
  }

  Future<void> _onLoadMostRecentSession(
      ImageLoadMostRecentSession event, Emitter<ImageState> emit) async {
    final mostRecentSession =
        ImageStorageService.getMostRecentlyVisitedSession();
    if (mostRecentSession != null && mostRecentSession.imageUrl.isNotEmpty) {
      // Update last visited time
      await ImageStorageService.updateLastVisitedTime(mostRecentSession.id);

      // Load the session
      textController.text = mostRecentSession.prompt;
      emit(state.copyWith(
        url: mostRecentSession.imageUrl,
        currentSessionId: mostRecentSession.id,
        currentPrompt: mostRecentSession.prompt,
        status: ImageStatus.complete,
      ));
    } else {
      // No existing sessions or session has no image, just initialize with empty state
      // Don't create a session until user actually generates an image
      emit(state.copyWith(
        status: ImageStatus.none,
        currentSessionId: null,
        currentPrompt: '',
        url: '',
      ));
    }
  }

  Future<void> _onLoadSession(
      ImageLoadSession event, Emitter<ImageState> emit) async {
    final session = ImageStorageService.getImageSession(event.sessionId);
    if (session != null && session.imageUrl.isNotEmpty) {
      // Update last visited time
      await ImageStorageService.updateLastVisitedTime(session.id);

      // Load the session
      textController.text = session.prompt;
      emit(state.copyWith(
        url: session.imageUrl,
        currentSessionId: session.id,
        currentPrompt: session.prompt,
        status: ImageStatus.complete,
      ));
    } else {
      // Session has no image, show Lottie animation
      emit(state.copyWith(
        status: ImageStatus.none,
        currentSessionId: session?.id,
        currentPrompt: session?.prompt ?? '',
        url: '',
      ));
    }
  }

  Future<void> _onCreateNewSession(
      ImageCreateNewSession event, Emitter<ImageState> emit) async {
    // Clear current state and create new session
    textController.clear();
    final newSession = ImageStorageService.createNewImageSession('', '');
    await ImageStorageService.saveImageSession(newSession);
    emit(ImageState(
      currentSessionId: newSession.id,
      status: ImageStatus.none,
    ));
  }

  @override
  Future<void> close() {
    textController.dispose();
    textFieldFocusNode.dispose();
    return super.close();
  }
}
