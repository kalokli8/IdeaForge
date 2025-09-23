import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../model/message.dart';

class ChatController extends GetxController {
  final textC = TextEditingController();

  final scrollC = ScrollController();

  final list = <Message>[
    Message(msg: 'Hello, How can I help you?', msgType: MessageType.bot)
  ].obs;

  Future<void> askQuestion() async {
    if (textC.text.trim().isNotEmpty) {
      //user
      list.add(Message(msg: textC.text, msgType: MessageType.user));
      list.add(Message(msg: '', msgType: MessageType.bot));
      _scrollDown();

      // COMMENTED OUT API CALL FOR TESTING
      // final res = await APIs.getAnswer(textC.text);

      // TEST DATA RESPONSE
      await Future.delayed(const Duration(seconds: 2)); // Simulate API delay
      final res = "This is a test response for: ${textC.text}";

      //ai bot
      list.removeLast();
      list.add(Message(msg: res, msgType: MessageType.bot));
      _scrollDown();

      textC.text = '';
    } else {
      // MyDialog.info('Ask Something!'); // Commented out for BLoC migration
    }
  }

  //for moving to end message
  void _scrollDown() {
    scrollC.animateTo(scrollC.position.maxScrollExtent,
        duration: const Duration(milliseconds: 500), curve: Curves.ease);
  }
}
