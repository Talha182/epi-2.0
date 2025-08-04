import 'dart:async';

import 'package:epi/controllers/bookmark_controller.dart';
import 'package:epi/widgets/customAppBar.dart';
import 'package:get/get.dart';
import 'package:epi/utils/ColorsSys.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zoom_widget/zoom_widget.dart';
import '../../models/content_model.dart';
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
  double _currentScale = 1.0; // Track current zoom scale
  bool _hasShownCompletionMessage = false; // ✅ Prevent multiple completion messages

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

      // ✅ Update progress in real-time (auto-completes at 100%)
      _updateContentProgress(progress * 100);
    }
  }

  // ✅ Method to update content progress with auto-completion
  Future<void> _updateContentProgress(double progressPercentage) async {
    int? userId = box.read('userId');
    if (userId == null) return;

    double existingProgress = _contentController.getContentProgress(widget.contentId);

    // Only update if new progress is higher
    if (progressPercentage > existingProgress) {
      await _contentController.updateContentProgress(widget.contentId, progressPercentage);

      // ✅ Show completion message when reaching 100% (only once)
      if (progressPercentage >= 100.0 && !_hasShownCompletionMessage) {
        _hasShownCompletionMessage = true;
        // _showCompletionMessage();
      }
    }
  }

  // // ✅ Show completion message
  // void _showCompletionMessage() {
  //   Get.snackbar(
  //     'Congratulations!',
  //     'You have completed this comic!',
  //     snackPosition: SnackPosition.BOTTOM,
  //     backgroundColor: Colors.green,
  //     colorText: Colors.white,
  //     duration: const Duration(seconds: 2),
  //     margin: const EdgeInsets.all(16),
  //   );
  // }

  // ✅ Method to mark comic as completed (for automatic completion only)
  Future<void> _markAsCompleted() async {
    await _contentController.updateContentProgress(widget.contentId, 100.0);
    if (!_hasShownCompletionMessage) {
      _hasShownCompletionMessage = true;
      // _showCompletionMessage();
    }
  }

  // ✅ Simplified save and exit method
  Future<void> _saveProgressAndExit() async {
    double progress = _progressNotifier.value * 100;

    // ✅ Update progress one final time before exiting (auto-completes if 100%)
    await _updateContentProgress(progress);

    Get.back();
  }

  Future<Size> _getImageSize(String imageUrl) async {
    final completer = Completer<Size>();
    final image = AssetImage(imageUrl);
    image.resolve(const ImageConfiguration()).addListener(
      ImageStreamListener(
            (ImageInfo info, bool _) {
          completer.complete(Size(
            info.image.width.toDouble(),
            info.image.height.toDouble(),
          ));
        },
        onError: (exception, stackTrace) {
          completer.completeError(exception, stackTrace);
        },
      ),
    );
    return completer.future;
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
          LayoutBuilder(
            builder: (context, constraints) {
              final imageWidth = constraints.maxWidth;
              return SingleChildScrollView(
                controller: _scrollController,
                physics: _allowParentScroll
                    ? const AlwaysScrollableScrollPhysics()
                    : const NeverScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                    minWidth: constraints.maxWidth,
                  ),
                  child: Column(
                    children: [
                      // Comic images
                      ...widget.images.map((imageUrl) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: FutureBuilder<Size>(
                            future: _getImageSize(imageUrl),
                            builder: (context, snapshot) {
                              if (snapshot.hasError) {
                                return const SizedBox(
                                  height: 200,
                                  child: Center(child: Text('Error loading image dimensions')),
                                );
                              }
                              if (!snapshot.hasData) {
                                return const SizedBox(
                                  height: 200,
                                  child: Center(child: CircularProgressIndicator()),
                                );
                              }
                              final imageSize = snapshot.data!;
                              final aspectRatio = imageSize.width / imageSize.height;
                              final imageHeight = imageWidth / aspectRatio;
                              return SizedBox(
                                width: imageWidth,
                                height: imageHeight,
                                child: GestureDetector(
                                  onScaleStart: (_) {
                                    setState(() => _allowParentScroll = false);
                                  },
                                  onScaleUpdate: (details) {
                                    setState(() {
                                      _currentScale = details.scale;
                                      _allowParentScroll = details.scale <= 1.0 &&
                                          details.focalPointDelta == Offset.zero;
                                    });
                                  },
                                  onScaleEnd: (_) {
                                    setState(() => _allowParentScroll = _currentScale <= 1.0);
                                  },
                                  child: Zoom(
                                    maxScale: 3.0,
                                    initScale: 1.0,
                                    centerOnScale: true,
                                    maxZoomWidth: imageWidth,
                                    maxZoomHeight: imageHeight,
                                    enableScroll: false,
                                    child: Image.asset(
                                      imageUrl,
                                      fit: BoxFit.contain,
                                      width: imageWidth,
                                      height: imageHeight,
                                      errorBuilder: (context, error, stackTrace) =>
                                      const Center(child: Text('Error loading image')),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
              );
            },
          ),

          // Progress indicator at the top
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