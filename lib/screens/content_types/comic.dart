// ignore_for_file: library_private_types_in_public_api, avoid_print

import 'package:epi/controllers/bookmark_controller.dart';
import 'package:epi/widgets/customAppBar.dart';
import 'package:get/get.dart';
import 'package:epi/utils/ColorsSys.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import '../../models/content_model.dart';
import '../../widgets/custom_zoom.dart';
import '../contents/content_controller.dart';

class ComicScreen extends StatefulWidget {
  final String title;
  final String moduleNumber;
  final List<String> images;
  final int contentId;

  const ComicScreen({
    super.key,
    required this.title,
    required this.moduleNumber,
    required this.images,
    required this.contentId,
  });

  @override
  _ComicScreenState createState() => _ComicScreenState();
}
class _ComicScreenState extends State<ComicScreen> {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _progressNotifier = ValueNotifier(0.0);
  bool _allowParentScroll = true;
  final ContentController _contentController = Get.find<ContentController>();
  final BookmarkController _bookmarkController = Get.find<BookmarkController>();
  final box = GetStorage();
  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateProgress);
  }

  void _updateProgress() {
    if (_scrollController.hasClients) {
      double maxScroll = _scrollController.position.maxScrollExtent;
      double currentScroll = _scrollController.position.pixels;
      double progress = maxScroll > 0 ? currentScroll / maxScroll : 0;
      _progressNotifier.value = progress;
    }
  }

  Future<void> _saveProgressAndExit() async {
    double progress = _progressNotifier.value * 100;
    int? userId = box.read('userId');
    var existingProgress = await _contentController.dbService.userProgressDao
        .getUserContentProgress(userId!, widget.contentId);
    if (existingProgress == null || progress > existingProgress.progress) {
      await _contentController.updateContentProgress(widget.contentId, progress);
    }
    Get.back();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _progressNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: widget.moduleNumber,
        showBackButton: true,
        showProfileImage: false,
        onBookmarkPressed: () {
          _bookmarkController.saveBookmark(
            contentId: widget.contentId,
            type: 'comic',
            moduleNumber: widget.moduleNumber,
            title: widget.title,
            data: ContentData(images: widget.images),
          );
        },
        showBookmark: true,
        onBackPressed: _saveProgressAndExit,
      ),
      body: Stack(
        children: [
          GestureDetector(
            onScaleStart: (_) {
              setState(() => _allowParentScroll = false);
            },
            onScaleEnd: (_) {
              setState(() => _allowParentScroll = true);
            },
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: _allowParentScroll
                  ? const BouncingScrollPhysics()
                  : const NeverScrollableScrollPhysics(),
              child: Column(
                children: widget.images.map((imageUrl) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: ZoomableImage(imagePath: imageUrl),
                  );
                }).toList(),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ValueListenableBuilder<double>(
              valueListenable: _progressNotifier,
              builder: (context, progress, child) {
                return LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey.shade300,
                  color: ColorSys.primary,
                  minHeight: 5,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}