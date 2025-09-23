import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../model/message.dart';

class MessageCard extends StatelessWidget {
  final Message message;

  const MessageCard({super.key, required this.message});

  // Helper method to sanitize text and prevent UTF-16 encoding errors
  String _sanitizeText(String text) {
    try {
      // Remove or replace problematic characters that can cause UTF-16 issues
      String sanitized = text
          .replaceAll(
              RegExp(r'[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F-\u009F]'),
              '') // Remove control characters
          .replaceAll(RegExp(r'[\uFFFD]'),
              '?') // Replace replacement characters with question marks
          .trim();

      return sanitized.trim();
    } catch (e) {
      // If sanitization fails, return a safe fallback
      return 'Unable to display message content';
    }
  }

  @override
  Widget build(BuildContext context) {
    const r = Radius.circular(15);

    return message.msgType == MessageType.bot

        //bot
        ? Container(
            margin: EdgeInsets.only(
                bottom: 20.h,
                left: 16.w,
                right: 16.w), // Equal padding on both sides
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey[800]
                    : Colors.grey[100],
                borderRadius:
                    BorderRadius.only(topLeft: r, topRight: r, bottomRight: r)),
            child: message.msg.isEmpty
                ? AnimatedTextKit(animatedTexts: [
                    TypewriterAnimatedText(
                      ' Please wait... ',
                      speed: const Duration(milliseconds: 100),
                    ),
                  ], repeatForever: true)
                : SelectableRegion(
                    focusNode: FocusNode(),
                    selectionControls: MaterialTextSelectionControls(),
                    child: Text(
                      _sanitizeText(message.msg),
                      style: TextStyle(
                        fontSize: 14.sp,
                        height: 1.4,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                  ),
          )

        //user
        : Container(
            margin: EdgeInsets.only(
                bottom: 20.h,
                left: 60.w, // More space on left to distinguish from bot
                right: 16.w),
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.blue[800]
                    : Colors.blue[100],
                borderRadius:
                    BorderRadius.only(topLeft: r, topRight: r, bottomLeft: r)),
            child: SelectableRegion(
              focusNode: FocusNode(),
              selectionControls: MaterialTextSelectionControls(),
              child: Text(
                _sanitizeText(message.msg),
                textAlign: TextAlign.left,
                style: TextStyle(
                  fontSize: 14.sp,
                  height: 1.4,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white70
                      : Colors.black87,
                ),
              ),
            ),
          );
  }
}
