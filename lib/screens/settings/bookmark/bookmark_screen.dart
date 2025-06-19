import 'dart:convert';
import 'package:epi/controllers/bookmark_controller.dart';
import 'package:epi/floor/Entities/bookmark_entity.dart';
import 'package:epi/models/content_model.dart';
import 'package:epi/screens/content_types/comic.dart';
import 'package:epi/screens/content_types/flashcards/flashcard_screen.dart';
import 'package:epi/screens/content_types/hotspotScreen.dart';
import 'package:epi/screens/content_types/interactive_video.dart';
import 'package:epi/screens/content_types/knog_game.dart';
import 'package:epi/screens/content_types/drag_drop_grid_screen.dart';
import 'package:epi/screens/content_types/map_game.dart';
import 'package:epi/screens/content_types/presentation_screen.dart';
import 'package:epi/utils/ColorsSys.dart';
import 'package:epi/widgets/customAppBar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class BookmarkScreen extends StatelessWidget {
  const BookmarkScreen({super.key});

  String getContentIcon(String type) {
    switch (type) {
      case 'comic':
        return 'assets/images/video.svg';
      case 'presentation':
        return 'assets/images/video.svg';
      case 'flashcards':
        return 'assets/images/flash.svg';
      case 'video':
        return 'assets/images/video.svg';
      case 'spotImage':
        return 'assets/images/spot-icon.svg';
      case 'knobGame':
        return 'assets/images/cold-chain.svg';
      case 'isometricGame':
        return 'assets/images/isometric.svg';
      case 'dragAndDrop':
        return 'assets/images/cold-chain.svg';
      default:
        return 'assets/images/video.svg';
    }
  }

  void navigateToContentScreen({
    required int moduleId,
    required String type,
    required int contentId,
    required String moduleNumber,
    required String title,
    required ContentData? data,

  }) {
    if (data == null) {
      Get.snackbar('Error', 'No content data available');
      return;
    }


    switch (type) {
      case 'comic':
        Get.to(() => ComicScreen(
          title: title,
          images: data.images ?? [],
          contentId: contentId,
          moduleNumber: moduleNumber,
        ));
        break;
      case 'presentation':
        Get.to(() => PresentationScreen(
          title: title,
          images: data.images ?? [],
          contentId: contentId,
          moduleNumber: moduleNumber,
        ));
        break;
      case 'flashcards':
        Get.to(() => FlashcardsScreen(
          title: title,
          images: data.images ?? [],
          contentId: contentId,
          moduleNumber: moduleNumber,
        ));
        break;
      case 'video':
        Get.to(() => InteractiveVideoScreen(
          title: title,
          data: data,
          contentId: contentId,
          moduleNumber: moduleNumber,
        ));
        break;
      case 'spotImage':
        Get.to(() => HotspotScreen(
          contentData: data,
          contentId: contentId,
          moduleNumber: moduleNumber,
          title: title,
        ));
        break;
      case 'knobGame':
        Get.to(() => KnobGameScreen(
          imageData: data.knobGameImages ?? [],
          contentId: contentId,
          moduleNumber: moduleNumber,
          title: title,
        ));
        break;
      case 'isometricGame':
        Get.to(() => IsometricGameScreen(
          gameImages: data.isometricGameImages ?? [],
              contentId: contentId,
        ));
        break;
      case 'dragAndDrop':
        Get.to(() => ColdChainGame(
          title: title,
          moduleNumber: moduleNumber.toString(),
          gameItems: data.dragAndDropGameItems ?? [],
          contentId: contentId,
        ));
        break;
      default:
        Get.snackbar('Error', 'Unsupported content type');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final BookmarkController bookmarkController = Get.find();

    return Scaffold(
      appBar: CustomAppBar(showBackButton: true),
      body: FutureBuilder<List<BookmarkEntity>>(
        future: bookmarkController.getBookmarks(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final bookmarks = snapshot.data!;
          if (bookmarks.isEmpty) {
            return const Center(child: Text("No bookmarks yet"));
          }

          return ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
            itemCount: bookmarks.length,
            itemBuilder: (context, index) {
              final bookmark = bookmarks[index];
              final icon = getContentIcon(bookmark.type);

              return BookmarkItem(
                title: bookmark.title,
                icon: icon,
                onTap: () {
                  final data = ContentData.fromJson(
                    jsonDecode(bookmark.dataJson),
                  );

                  navigateToContentScreen(
                    moduleId: bookmark.moduleId,
                    contentId: bookmark.contentId,
                    type: bookmark.type,
                    title: bookmark.title,
                    data: data,
                    moduleNumber: bookmark.moduleNumber,

                  );
                },
                showDivider: index != bookmarks.length - 1,
              );
            },
          );
        },
      ),
    );
  }
}

// Custom Widget for Bookmark Items
class BookmarkItem extends StatelessWidget {
  final String title;
  final String icon;
  final VoidCallback onTap;
  final bool showDivider;

  const BookmarkItem({
    super.key,
    required this.title,
    required this.onTap,
    required this.icon,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    final appTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: screenHeight * 0.012),
            child: Row(
              children: [
                SvgPicture.asset("assets/images/bookmarked.svg",
                    width: screenWidth * 0.05),
                SizedBox(width: screenWidth * 0.05),
                Expanded(
                  child: Text(
                    title,
                    style: appTheme.bodySmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                SizedBox(
                  width: screenWidth * 0.08,
                  height: screenWidth * 0.08,
                  child: Container(
                      padding: EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ColorSys.secondaryLight,
                      ),
                      child: SvgPicture.asset(icon)),
                ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(
            thickness: screenHeight * 0.0015,
            color: Colors.grey.shade300,
          ),
      ],
    );
  }
}
