import 'package:epi/utils/ColorsSys.dart';
import 'package:epi/widgets/customAppBar.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_animate/flutter_animate.dart';

import 'chat/chat_bubble.dart';
import 'chat/chat_model.dart';

class ChatbotScreen extends StatefulWidget {
  @override
  _ChatbotScreenState createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  Future<void> _sendMessage(String message) async {
    setState(() {
      _messages.add(ChatMessage(
        text: message,
        isMe: true,
        sender: "Me",
        time: _formatTime(DateTime.now()),
        avatarUrl: "assets/images/default_avatar.png",
      ));
      _isLoading = true;
    });
    _messageController.clear();

    try {
      final response = await http.post(
        Uri.parse('https://viztribe.com/chatbot/query'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'query': message}),
      );

      final responseBody = json.decode(response.body);
      await Future.delayed(Duration(seconds: 2));

      setState(() {
        _isLoading = false;
        _messages.add(ChatMessage(
          text: responseBody['answer'] ?? 'No response',
          isMe: false,
          sender: "Mithu",
          time: _formatTime(DateTime.now()),
          avatarUrl: "assets/images/app-bird.png",
        ));
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _messages.add(ChatMessage(
          text: 'Error: ${e.toString()}',
          isMe: false,
          sender: "Mithu",
          time: _formatTime(DateTime.now()),
          avatarUrl: "assets/images/app-bird.png",
        ));
      });
    }
  }

  String _formatTime(DateTime time) {
    return "${time.hour}:${time.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    // Use MediaQuery to get screen dimensions
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final screenHeight = mediaQuery.size.height;

    // Responsive calculations
    final containerHeight = screenHeight * 0.75; // 75% of screen height
    final imageSize = screenWidth * 0.5; // 50% of screen width
    final imageOffset = imageSize / 2;

    return Scaffold(
      appBar: CustomAppBar(
        showBackButton: true,
        title: "Ask Mithu",
      ),
      body: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Stack(
            children: [
              Positioned(
                bottom: mediaQuery.padding.bottom + 10,
                left: screenWidth * 0.05,
                right: screenWidth * 0.05,
                child: Container(
                  height: containerHeight,
                  width: screenWidth,
                  decoration: BoxDecoration(
                    color: ColorSys.primaryLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      // Chat messages
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: imageOffset + 12,
                          ),
                          child: ListView.builder(
                            reverse: true,
                            itemCount: _messages.length,
                            itemBuilder: (context, index) {
                              final message =
                                  _messages[_messages.length - 1 - index];
                              return ChatBubble(message: message).animate(
                                effects: [
                                  FadeEffect(
                                    duration: Duration(milliseconds: 300),
                                    begin: 0.0,
                                    end: 1.0,
                                  ),
                                  SlideEffect(
                                    begin: Offset(message.isMe ? 0.2 : -0.2, 0),
                                    end: Offset(0, 0),
                                    duration: Duration(milliseconds: 300),
                                    curve: Curves.easeOut,
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),

                      // Typing Indicator (if needed)
                      if (_isLoading)
                        Padding(
                          padding:
                              const EdgeInsets.only(left: 16.0, bottom: 8.0),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: _buildTypingIndicator(),
                          ),
                        ),

                      // Message Input
                      _buildMessageInput(context),
                    ],
                  ),

                ),
              ),
              // Overlapping Image positioned relative to container's top
              Positioned(
                left: 0,
                right: 0,
                bottom: containerHeight - imageOffset,
                child: Container(
                  width: imageSize,
                  height: imageSize,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage("assets/images/mithu-bot.png"),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageInput(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Container(
        decoration: BoxDecoration(
          color: ColorSys.primaryLight,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                minLines: 1,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: "Type your text here",
                  hintStyle: TextStyle(
                    fontFamily: "UrduType",
                    fontSize: 16,
                    color: ColorSys.gray,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
              ),
            ),
            IconButton(
              icon: Icon(Icons.send_rounded, color: ColorSys.primary),
              onPressed: () {
                if (_messageController.text.trim().isNotEmpty) {
                  _sendMessage(_messageController.text.trim());
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildDot(0),
        SizedBox(width: 6),
        _buildDot(1),
        SizedBox(width: 6),
        _buildDot(2),
      ],
    ).animate(
      onPlay: (controller) => controller.repeat(),
      effects: [
        ScaleEffect(
          begin: Offset(0.95, 0.95),
          end: Offset(1.0, 1.0),
          duration: Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        ),
      ],
    );
  }

  Widget _buildDot(int index) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: ColorSys.primary,
        shape: BoxShape.circle,
      ),
    ).animate(
      delay: Duration(milliseconds: index * 200),
      effects: [
        ScaleEffect(
          begin: Offset(1.0, 1.0),
          end: Offset(0.5, 0.5),
          duration: Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        ),
        FadeEffect(
          begin: 1.0,
          end: 0.5,
          duration: Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        ),
      ],
      onPlay: (controller) => controller.repeat(reverse: true),
    );
  }
}