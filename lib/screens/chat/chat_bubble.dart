import 'package:epi/utils/ColorsSys.dart';
import 'package:flutter/material.dart';
import 'chat_model.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;

  const ChatBubble({super.key, required this.message});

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
          left: isMe ? 0 : screenWidth * 0.04, // ✅ added extra space for avatar
          right: isMe ? screenWidth * 0.04 : 0,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Message Bubble
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: screenWidth * 0.7, // Max width limit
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
                    color: isMe ? ColorSys.primary : ColorSys.primaryLight,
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
                      if (!isMe) // Show sender name for other users
                        Padding(
                          padding: EdgeInsets.only(left: screenWidth * 0.1),
                          child: Text(message.sender,
                              style: appTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: ColorSys.primary,
                              )),
                        ),
                      SizedBox(height: screenWidth * 0.02),

                      // Message Text
                      Text(message.text,
                          style: appTheme.bodySmall?.copyWith(
                            color: isMe ? Colors.white : ColorSys.primary,
                          )),

                      SizedBox(height: screenWidth * 0.015),

                      // Timestamp with Star Icon
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Icon(Icons.star,
                            //     size: screenWidth * 0.03,
                            //     color: isMe ? Colors.white : ColorSys.primary),
                            SizedBox(width: screenWidth * 0.01),
                            Text(message.time,
                                style: appTheme.bodySmall?.copyWith(
                                  color: isMe ? Colors.grey : ColorSys.primary,
                                )),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Reaction Emoji (Bottom-left for "Me", Bottom-right for Others)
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

            // Avatar Positioned on Top Left for Other Users
            if (!isMe)
              Positioned(
                top: -screenWidth * 0.035,
                left: -screenWidth * 0.015,
                child: CircleAvatar(
                  backgroundImage: AssetImage(message.avatarUrl),
                  radius: screenWidth * 0.060,
                  backgroundColor: Colors
                      .purple.shade100, // Slightly matching the chat theme
                ),
              ),
          ],
        ),
      ),
    );
  }
}
