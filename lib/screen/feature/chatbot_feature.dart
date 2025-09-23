import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ai_assistant/bloc/chat/chat_bloc.dart';
import 'package:ai_assistant/bloc/chat/chat_event.dart';
import 'package:ai_assistant/bloc/chat/chat_state.dart';
import 'package:ai_assistant/constants/app_constants.dart';
import 'package:ai_assistant/widget/chat_history_drawer.dart';
import 'package:ai_assistant/widget/message_card.dart';

class ChatBotFeature extends StatefulWidget {
  const ChatBotFeature({super.key});

  @override
  State<ChatBotFeature> createState() => _ChatBotFeatureState();
}

class _ChatBotFeatureState extends State<ChatBotFeature> {
  late ChatBloc chatBloc;
  bool _shouldUseReverse = false;
  bool _isNewConversation = true;
  Timer? _autoScrollTimer; // Timer to control auto-scroll frequency

  @override
  void initState() {
    super.initState();
    chatBloc = context.read<ChatBloc>();
    chatBloc.add(const ChatLoadMostRecentSession());

    // No scroll listener needed - allow manual scrolling at all times
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    super.dispose();
  }

  // Check if content overflows the screen and should use reverse mode
  void _checkContentOverflow() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (chatBloc.scrollController.hasClients) {
        final maxScrollExtent =
            chatBloc.scrollController.position.maxScrollExtent;
        final viewportHeight =
            chatBloc.scrollController.position.viewportDimension;

        // If content height exceeds viewport, switch to reverse mode
        if (maxScrollExtent > viewportHeight * 0.8) {
          // 80% threshold
          if (!_shouldUseReverse) {
            setState(() {
              _shouldUseReverse = true;
            });
          }
        }
      }
    });
  }

  // Check if we should use reverse mode based on message count and screen size
  bool _shouldUseReverseForMessages(List<dynamic> messages) {
    // If we have more than 4 messages, likely to overflow on most screens
    if (messages.length > 4) {
      return true;
    }

    // For existing chats with many messages, always use reverse
    // But only if it's NOT a new chat (more than just welcome + first exchange)
    if (messages.length > 2) {
      // Check if this looks like an existing conversation
      // (has multiple user-bot exchanges)
      int userMessageCount = 0;

      for (var message in messages) {
        if (message.msgType.toString().contains('user')) {
          userMessageCount++;
        }
      }

      // If it has multiple exchanges (more than 1 user message), it's an ongoing conversation
      if (userMessageCount > 1) {
        return true;
      }
    }

    // For new conversations, don't use reverse until we have enough content
    if (_isNewConversation && messages.length <= 3) {
      return false;
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.history),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
        ],
      ),
      endDrawer: const ChatHistoryDrawer(),
      resizeToAvoidBottomInset: true, // Ensure proper keyboard handling
      body: BlocConsumer<ChatBloc, ChatState>(
        listener: (context, state) {
          if (state is ChatLoaded) {
            // Check if content overflows and adjust reverse mode accordingly
            _checkContentOverflow();

            // Update new conversation state
            if (_isNewConversation && state.messages.length > 3) {
              setState(() {
                _isNewConversation = false;
              });
            }

            // Scroll behavior based on reverse mode
            final shouldReverse = _shouldUseReverse ||
                _shouldUseReverseForMessages(state.messages);
            if (shouldReverse) {
              // Content overflowed or existing conversation - scroll to bottom (latest messages)
              chatBloc.scrollController.animateTo(
                0.0, // This is the bottom when reverse: true
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
              );
            } else {
              // Content fits on screen - scroll to top (welcome message)
              chatBloc.scrollController.animateTo(
                0.0,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
              );
            }
          }

          // Also check overflow when typing starts (new message being added)
          if (state is ChatTyping) {
            _checkContentOverflow();
            // Cancel any existing auto-scroll timer - let ChatBloc handle scrolling
            _autoScrollTimer?.cancel();
          }
        },
        builder: (context, state) {
          return Stack(
            children: [
              // Main chat content
              ClipRect(
                child: ListView.builder(
                  controller: chatBloc.scrollController,
                  reverse: _shouldUseReverse ||
                      _shouldUseReverseForMessages(state
                          .messages), // Use reverse when content overflows or for existing conversations
                  padding: EdgeInsets.only(
                    top: 16.h,
                    bottom: 100.h,
                    left: 16.w,
                    right: 16.w,
                  ),
                  itemCount: state.messages.length,
                  itemBuilder: (context, index) {
                    // Show messages in normal order when not using reverse
                    // Show messages in reverse order when using reverse (content overflowed or existing conversation)
                    final shouldReverse = _shouldUseReverse ||
                        _shouldUseReverseForMessages(state.messages);
                    final message = shouldReverse
                        ? state.messages[state.messages.length - 1 - index]
                        : state.messages[index];
                    return MessageCard(message: message);
                  },
                ),
              ),

              // Input area
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    border: Border(
                      top: BorderSide(
                        color: Theme.of(context).dividerColor,
                        width: 1,
                      ),
                    ),
                  ),
                  child: Stack(
                    children: [
                      // TextField
                      TextFormField(
                        controller: chatBloc.textController,
                        focusNode: chatBloc.textFieldFocusNode,
                        enabled: !(state is ChatTyping || state is ChatLoading),
                        autofocus:
                            false, // Don't auto-focus to prevent keyboard issues
                        keyboardType: TextInputType.multiline,
                        textInputAction: TextInputAction.newline,
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Type your message...',
                          hintStyle: TextStyle(
                            color: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.color
                                ?.withValues(alpha: 0.6),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25.r),
                          ),
                          contentPadding: EdgeInsets.only(
                            left: 20.w,
                            right: 60.w, // Make space for button
                            top: 12.h,
                            bottom: 12.h,
                          ),
                        ),
                        textAlign: TextAlign.left,
                        maxLines: null,
                        onTap: () {
                          // Ensure keyboard shows when tapping
                          chatBloc.textFieldFocusNode.requestFocus();
                        },
                      ),

                      // Send button positioned at bottom right
                      Positioned(
                        right: 8.w,
                        bottom: 8.h,
                        child: CircleAvatar(
                          radius: 20.r,
                          backgroundColor:
                              (state is ChatTyping || state is ChatLoading)
                                  ? Theme.of(context)
                                      .primaryColor
                                      .withValues(alpha: 0.5)
                                  : Theme.of(context).primaryColor,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            onPressed: (state is ChatTyping ||
                                    state is ChatLoading)
                                ? null
                                : () {
                                    final question =
                                        chatBloc.textController.text.trim();

                                    // Enhanced input validation
                                    if (question.isEmpty) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content:
                                              Text('Please enter a message'),
                                          duration: Duration(seconds: 2),
                                        ),
                                      );
                                      return;
                                    }

                                    if (question.length < 2) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text('Message too short'),
                                          duration: Duration(seconds: 2),
                                        ),
                                      );
                                      return;
                                    }

                                    if (question.length > 1000) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text('Message too long'),
                                          duration: Duration(seconds: 2),
                                        ),
                                      );
                                      return;
                                    }

                                    // Clear the text field
                                    chatBloc.textController.clear();

                                    // Send the question
                                    chatBloc.add(ChatAskQuestion(question));
                                  },
                            icon: Icon(
                              Icons.send,
                              color: Colors.white,
                              size: 20.sp,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
