import 'package:equatable/equatable.dart';

abstract class ImageEvent extends Equatable {
  const ImageEvent();

  @override
  List<Object> get props => [];
}

class ImageCreateRequested extends ImageEvent {
  final String prompt;

  const ImageCreateRequested(this.prompt);

  @override
  List<Object> get props => [prompt];
}

class ImageSearchRequested extends ImageEvent {
  final String prompt;

  const ImageSearchRequested(this.prompt);

  @override
  List<Object> get props => [prompt];
}

class ImageDownloadRequested extends ImageEvent {
  const ImageDownloadRequested();
}

class ImageShareRequested extends ImageEvent {
  const ImageShareRequested();
}

class ImageUrlChanged extends ImageEvent {
  final String url;

  const ImageUrlChanged(this.url);

  @override
  List<Object> get props => [url];
}

class ImageReset extends ImageEvent {
  const ImageReset();
}

class ImageDownloadCompleted extends ImageEvent {
  const ImageDownloadCompleted();
}

class ImageShareCompleted extends ImageEvent {
  const ImageShareCompleted();
}

class ImageLoadMostRecentSession extends ImageEvent {
  const ImageLoadMostRecentSession();
}

class ImageLoadSession extends ImageEvent {
  final String sessionId;

  const ImageLoadSession(this.sessionId);

  @override
  List<Object> get props => [sessionId];
}

class ImageCreateNewSession extends ImageEvent {
  const ImageCreateNewSession();
}
