import 'package:epi/screens/chat/group_setting.dart';
import 'package:epi/widgets/customAppBar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart'; // Import emoji picker package
import '../../utils/ColorsSys.dart';
import 'chat_controller.dart';
import 'chat_bubble.dart';

class ChatScreen extends StatelessWidget {
  final String groupName;
  final ChatController chatController = Get.put(ChatController());

  ChatScreen({super.key, required this.groupName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        showThreeDots: true,
        showBackButton: true,
        title: groupName,
        onThreeDotsPressed: (){
          Get.to(() => GroupSettingsScreen());
        },
      ),
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            // Close keyboard
            FocusManager.instance.primaryFocus?.unfocus();
            // Close emoji picker if open
            if (chatController.showEmojiPicker.value) {
              chatController.showEmojiPicker.value = false;
            }
            // Hide reaction box if open
            chatController.hideReactionBox();
          },
          child: Stack(
            children: [
              Column(
                children: [
                  Expanded(
                    child: Obx(
                          () => ListView.builder(
                        padding: EdgeInsets.all(12),
                        itemCount: chatController.messages.length,
                        itemBuilder: (context, index) {
                          return ChatBubble(message: chatController.messages[index]);
                        },
                      ),
                    ),
                  ),
                  // Show emoji picker if enabled
        
                  _buildMessageInput(context),
                  Obx(() => chatController.showEmojiPicker.value
                      ? _buildEmojiPicker()
                      : SizedBox()),
                ],
              ),
              ReactionBox(),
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
            // Emoji Button
            IconButton(
              icon: Icon(
                chatController.showEmojiPicker.value
                    ? Icons.keyboard // Show keyboard icon if picker is open
                    : Icons.emoji_emotions_outlined, // Show emoji icon otherwise
                color: ColorSys.primary,
              ),
              onPressed: () {
                chatController.toggleEmojiPicker();
              },
            ),

            // TextField
            Expanded(
              child: TextField(
                controller: chatController.textController,
                minLines: 1,
                maxLines: 3,
                onChanged: (text) {
                  chatController.updateMessageText(text);
                },
                onTap: () {
                  // Hide emoji picker when tapping the text field
                  if (chatController.showEmojiPicker.value) {
                    chatController.showEmojiPicker.value = false;
                  }
                },
                decoration: InputDecoration(
                  hintText: "Type your text here",
                  hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: ColorSys.gray
                  ),
                  border: InputBorder.none,
                  contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
              ),
            ),

            // Attachment Button
            // IconButton(
            //   icon: Icon(Icons.attach_file_rounded, color: ColorSys.primary),
            //   onPressed: () {},
            // ),

            // Send/Mic Button (Fixed for Emojis)
            Obx(
                  () => chatController.messageText.value.isEmpty
                  ? IconButton(
                icon:
                Icon(Icons.send_rounded, color: ColorSys.gray),
                onPressed: () {},
              )
                  : IconButton(
                icon: Icon(Icons.send_rounded, color: ColorSys.primary),
                onPressed: () {
                  chatController.sendMessage(
                      chatController.messageText.value);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Emoji Picker Widget (Fixed for Send Button)
  // Emoji Picker Widget (Fixed for Send Button)
  Widget _buildEmojiPicker() {
    return SizedBox(
      height: 250, // Set a fixed height to prevent overflow
      child: EmojiPicker(
        textEditingController: chatController.textController, // Link controller
        config: Config(
          checkPlatformCompatibility: true,
          emojiViewConfig: EmojiViewConfig(
            emojiSizeMax: 28,
          ),
        ),
        onEmojiSelected: (category, emoji) {
          // **Remove manual appending**
          chatController.updateMessageText(chatController.textController.text);
        },
      ),
    );
  }

}
