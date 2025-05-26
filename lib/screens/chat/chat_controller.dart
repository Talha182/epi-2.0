import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'chat_model.dart';

class ChatController extends GetxController {
  var showEmojiPicker = false.obs;
  var messageText = "".obs;
  var selectedMessage = Rxn<ChatMessage>();
  var reactionBoxPosition = Rxn<Offset>();

  void showReactionBox(ChatMessage message, Offset position) {
    selectedMessage.value = message;
    reactionBoxPosition.value = position;
  }

  void addReaction(ChatMessage message, String reaction) {
    int index = messages.indexWhere((msg) => msg == message);
    if (index != -1) {
      messages[index] = ChatMessage(
        sender: message.sender,
        text: message.text,
        time: message.time,
        isMe: message.isMe,
        avatarUrl: message.avatarUrl,
        reaction: reaction,
      );
    }
    hideReactionBox();
  }

  void hideReactionBox() {
    selectedMessage.value = null;
    reactionBoxPosition.value = null;
  }

  TextEditingController textController = TextEditingController(); // Add this

  void toggleEmojiPicker() {
    showEmojiPicker.value = !showEmojiPicker.value; // Toggle emoji picker
  }

  var messages = <ChatMessage>[
    ChatMessage(
      text: "Lorem ipsum dolor sit amet, consectetur adipiscing elit",
      isMe: false,
      sender: "Khuram",
      time: "12:48 pm",
      avatarUrl: "https://via.placeholder.com/50", // Replace with real image
    ),
    ChatMessage(
      text: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Lorem ipsum dolor sit amet, consectetur adipiscing elit",
      isMe: true,
      sender: "Me",
      time: "12:48 pm",
      avatarUrl: "",
    ),
    ChatMessage(
      text: "Lorem ipsum dolor",
      isMe: true,
      sender: "Me",
      time: "12:48 pm",
      avatarUrl: "",
    ),
  ].obs;

  void sendMessage(String text) {
    if (text.isNotEmpty) {
      messages.add(
        ChatMessage(
          text: text,
          isMe: true,
          sender: "Me",
          time: "${DateTime.now().hour}:${DateTime.now().minute} pm",
          avatarUrl: "",
        ),
      );
      messageText.value = "";  // Clear the message text state
      textController.clear();  // Clear the TextField
    }
  }

  void updateMessageText(String text) {
    messageText.value = text; // Update message text
  }
}

class ReactionBox extends StatelessWidget {

  ReactionBox({super.key});
  final ChatController chatController = Get.find<ChatController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (chatController.selectedMessage.value == null ||
          chatController.reactionBoxPosition.value == null) {
        return SizedBox.shrink();
      }

      return Positioned(
        left: chatController.reactionBoxPosition.value!.dx - 20,
        top: chatController.reactionBoxPosition.value!.dy - 50,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: ["👍", "❤️", "😂", "😮", "😢", "🔥"].map((emoji) {
                return GestureDetector(
                  onTap: () {
                    chatController.addReaction(
                        chatController.selectedMessage.value!, emoji);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(emoji, style: TextStyle(fontSize: 22)),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      );
    });
  }
}