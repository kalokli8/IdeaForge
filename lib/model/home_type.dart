import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../screen/feature/chatbot_feature.dart';
import '../screen/feature/image_feature.dart';

enum HomeType { aiChatBot, aiImage }

extension MyHomeType on HomeType {
  //title
  String get title {
    switch (this) {
      case HomeType.aiChatBot:
        return 'AI ChatBot';
      case HomeType.aiImage:
        return 'AI Image Creator';
    }
  }

  //lottie
  String get lottie {
    switch (this) {
      case HomeType.aiChatBot:
        return 'ai_chat.json';
      case HomeType.aiImage:
        return 'ai_image.json';
    }
  }

  //for alignment
  bool get leftAlign {
    switch (this) {
      case HomeType.aiChatBot:
        return true;
      case HomeType.aiImage:
        return false;
    }
  }

  //for padding
  EdgeInsets get padding {
    switch (this) {
      case HomeType.aiChatBot:
        return const EdgeInsets.all(10);
      case HomeType.aiImage:
        return EdgeInsets.only(
          top: 10.h,
          bottom: 10.h,
        );
    }
  }

  //for navigation
  Widget Function(BuildContext) get onTap {
    switch (this) {
      case HomeType.aiChatBot:
        return (context) => const ChatBotFeature();
      case HomeType.aiImage:
        return (context) => const ImageFeature();
    }
  }
}
