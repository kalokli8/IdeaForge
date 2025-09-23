import 'package:equatable/equatable.dart';

enum ImageStatus { none, loading, complete, error, downloading, sharing }

class ImageState extends Equatable {
  final ImageStatus status;
  final String url;
  final List<String> imageList;
  final String? errorMessage;
  final bool showSuccessMessage;
  final String? currentSessionId;
  final String currentPrompt;

  const ImageState({
    this.status = ImageStatus.none,
    this.url = '',
    this.imageList = const [],
    this.errorMessage,
    this.showSuccessMessage = true,
    this.currentSessionId,
    this.currentPrompt = '',
  });

  ImageState copyWith({
    ImageStatus? status,
    String? url,
    List<String>? imageList,
    String? errorMessage,
    bool? showSuccessMessage,
    String? currentSessionId,
    String? currentPrompt,
  }) {
    return ImageState(
      status: status ?? this.status,
      url: url ?? this.url,
      imageList: imageList ?? this.imageList,
      errorMessage: errorMessage ?? this.errorMessage,
      showSuccessMessage: showSuccessMessage ?? this.showSuccessMessage,
      currentSessionId: currentSessionId ?? this.currentSessionId,
      currentPrompt: currentPrompt ?? this.currentPrompt,
    );
  }

  @override
  List<Object?> get props => [
        status,
        url,
        imageList,
        errorMessage,
        showSuccessMessage,
        currentSessionId,
        currentPrompt,
      ];
}
