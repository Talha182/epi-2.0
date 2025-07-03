import 'package:epi/utils/ColorsSys.dart';
import 'package:flutter/material.dart';
import 'chat_model.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback? onPlayAudio;

  const ChatBubble({
    Key? key,
    required this.message,
    this.onPlayAudio,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool isMe = message.isMe;
    double screenWidth = MediaQuery.of(context).size.width;
    final appTheme = Theme.of(context).textTheme;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(
          top: screenWidth * 0.015,
          bottom: screenWidth * 0.015,
          left: isMe ? 0 : screenWidth * 0.04,
          right: isMe ? screenWidth * 0.04 : 0,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Message Bubble
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: screenWidth * 0.7,
              ),
              child: IntrinsicWidth(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.04,
                    vertical: screenWidth * 0.03,
                  ),
                  margin: EdgeInsets.only(
                    left: isMe ? screenWidth * 0.1 : 0,
                    right: isMe ? 0 : screenWidth * 0.1,
                  ),
                  decoration: BoxDecoration(
                    color: message.isTranscription
                        ? Colors.grey.withOpacity(0.3)
                        : isMe
                        ? ColorSys.primary
                        : ColorSys.primaryLight,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(screenWidth * 0.04),
                      topRight: Radius.circular(screenWidth * 0.04),
                      bottomLeft: isMe
                          ? Radius.circular(screenWidth * 0.04)
                          : Radius.circular(0),
                      bottomRight: isMe
                          ? Radius.circular(0)
                          : Radius.circular(screenWidth * 0.04),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Sender name for non-me messages and non-transcription
                      if (!isMe && !message.isTranscription)
                        Padding(
                          padding: EdgeInsets.only(left: screenWidth * 0.1),
                          child: Text(
                            message.sender,
                            style: appTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: ColorSys.primary,
                            ),
                          ),
                        ),

                      if (!isMe && !message.isTranscription)
                        SizedBox(height: screenWidth * 0.02),

                      // Voice message UI or regular text
                      if (message.isVoiceMessage && message.audioPath != null)
                        _buildVoiceMessageUI(screenWidth, appTheme, isMe)
                      else
                        _buildTextMessage(screenWidth, appTheme, isMe),

                      SizedBox(height: screenWidth * 0.015),

                      // Timestamp (not shown for transcription messages)
                      if (!message.isTranscription)
                        Align(
                          alignment: Alignment.bottomRight,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(width: screenWidth * 0.01),
                              Text(
                                message.time,
                                style: appTheme.bodySmall?.copyWith(
                                  color: isMe ? Colors.grey : ColorSys.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            // Reaction Emoji
            if (message.reaction != null)
              Positioned(
                bottom: -screenWidth * 0.035,
                left: isMe ? screenWidth * 0.13 : null,
                right: isMe ? null : screenWidth * 0.13,
                child: Container(
                  padding: EdgeInsets.all(screenWidth * 0.005),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ColorSys.primaryLight,
                  ),
                  child: Text(
                    message.reaction!,
                    style: TextStyle(fontSize: screenWidth * 0.045),
                  ),
                ),
              ),

            // Avatar for other users (not shown for transcription messages)
            if (!isMe && !message.isTranscription)
              Positioned(
                top: -screenWidth * 0.035,
                left: -screenWidth * 0.015,
                child: CircleAvatar(
                  backgroundImage: AssetImage(message.avatarUrl),
                  radius: screenWidth * 0.060,
                  backgroundColor: Colors.purple.shade100,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildVoiceMessageUI(double screenWidth, TextTheme appTheme, bool isMe) {
    return Container(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Play button
          GestureDetector(
            onTap: onPlayAudio,
            child: Container(
              padding: EdgeInsets.all(screenWidth * 0.02),
              decoration: BoxDecoration(
                color: isMe
                    ? Colors.white.withOpacity(0.2)
                    : ColorSys.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.play_arrow,
                color: isMe ? Colors.white : ColorSys.primary,
                size: screenWidth * 0.05,
              ),
            ),
          ),

          SizedBox(width: screenWidth * 0.02),

          // Voice message content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Voice message indicator
                Row(
                  children: [
                    Icon(
                      Icons.mic,
                      size: screenWidth * 0.04,
                      color: isMe
                          ? Colors.white.withOpacity(0.8)
                          : ColorSys.primary.withOpacity(0.7),
                    ),
                    SizedBox(width: screenWidth * 0.01),
                    Text(
                      "Voice message",
                      style: appTheme.bodySmall?.copyWith(
                        color: isMe ? Colors.white : ColorSys.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),

                // Show transcribed/response text if it's not just the voice emoji
                if (message.text != "🎵 Voice message")
                  Padding(
                    padding: EdgeInsets.only(top: screenWidth * 0.01),
                    child: Text(
                      message.text,
                      style: appTheme.bodySmall?.copyWith(
                        fontSize: screenWidth * 0.03,
                        color: isMe
                            ? Colors.white.withOpacity(0.8)
                            : ColorSys.primary.withOpacity(0.7),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextMessage(double screenWidth, TextTheme appTheme, bool isMe) {
    return Text(
      message.text,
      style: appTheme.bodySmall?.copyWith(
        color: message.isTranscription
            ? Colors.grey[600]
            : isMe
            ? Colors.white
            : ColorSys.primary,
        fontSize: message.isTranscription
            ? screenWidth * 0.03
            : appTheme.bodySmall?.fontSize,
        fontStyle: message.isTranscription
            ? FontStyle.italic
            : FontStyle.normal,
      ),
    );
  }
}