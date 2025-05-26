import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/ColorsSys.dart';
import '../../widgets/customAppBar.dart';
import 'chat_screen.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart'; // Import the package

class Group {
  final String name;
  final String imageUrl;
  final String message;

  Group({required this.name, required this.imageUrl, required this.message});
}

class GroupScreen extends StatelessWidget {
  

  GroupScreen({super.key});
final List<Group> groups = [
    Group(
      name: "Group A",
      imageUrl: "assets/images/groupA.png",
      message: "New Message",
    ),
    Group(
      name: "Group B",
      imageUrl: "assets/images/groupB.png",
      message: "New Message",
    ),
  ];
  @override
  Widget build(BuildContext context) {
    final appTheme = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        showSearchIcon: true,
        showNotificationIcon: true,
        showProfileImage: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: AnimationLimiter(
          child: ListView.builder(
            itemCount: groups.length,
            itemBuilder: (context, index) {
              return AnimationConfiguration.staggeredList(
                position: index,
                duration: const Duration(milliseconds: 375),
                child: SlideAnimation(
                  verticalOffset: 50.0,
                  child: FadeInAnimation(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: ColorSys.primaryLight,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.all(12),
                          leading: CircleAvatar(
                            radius: 25,
                            backgroundImage: AssetImage(groups[index].imageUrl),
                          ),
                          title: Text(
                            groups[index].name,
                            style: appTheme.bodyLarge?.copyWith(
                                color: Colors.black, fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            groups[index].message,
                            style: appTheme.bodySmall?.copyWith(color: ColorSys.primary),
                          ),
                          onTap: () {
                            // Navigate to ChatScreen with group name
                            Get.to(() => ChatScreen(groupName: groups[index].name));
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}