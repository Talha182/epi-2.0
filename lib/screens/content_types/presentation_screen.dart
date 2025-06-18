import 'package:epi/controllers/bookmark_controller.dart';
import 'package:epi/utils/ColorsSys.dart';
import 'package:epi/widgets/customAppBar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:photo_view/photo_view.dart';
import '../../../models/content_model.dart';
import '../../../widgets/custom_zoom.dart';
import '../contents/content_controller.dart';

class PresentationScreen extends StatefulWidget {
  final String title;
  final String moduleNumber;
  final List<String> images;
  final int contentId;

  const PresentationScreen({
    super.key,
    required this.title,
    required this.moduleNumber,
    required this.images,
    required this.contentId,
  });

  @override
  _PresentationScreenState createState() => _PresentationScreenState();
}

class _PresentationScreenState extends State<PresentationScreen> {
  final PageController _pageController = PageController();
  final ValueNotifier<int> _currentPageNotifier = ValueNotifier(0);
  final ContentController _contentController = Get.find<ContentController>();
  final BookmarkController _bookmarkController = Get.find<BookmarkController>();
  final box = GetStorage();

  @override
  void initState() {
    super.initState();
    // Force landscape orientation
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _pageController.addListener(_updatePage);
  }

  void _updatePage() {
    if (_pageController.hasClients) {
      _currentPageNotifier.value = _pageController.page?.round() ?? 0;
    }
  }

  Future<void> _saveProgressAndExit() async {
    double progress = widget.images.isEmpty
        ? 0
        : (_currentPageNotifier.value + 1) / widget.images.length * 100;
    int? userId = box.read('userId');
    if (userId == null) {
      Get.snackbar('Error', 'User ID not found. Please log in again.',
          backgroundColor: ColorSys.primary, colorText: Colors.white);
      return;
    }
    if (widget.images.isEmpty) {
      Get.snackbar('Error', 'No slides available to save progress.',
          backgroundColor: ColorSys.primary, colorText: Colors.white);
      return;
    }
    var existingProgress = await _contentController.dbService.userProgressDao
        .getUserContentProgress(userId, widget.contentId);
    if (existingProgress == null || progress > existingProgress.progress) {
      await _contentController.updateContentProgress(
          widget.contentId, progress);
    }
    Get.back();
  }

  @override
  void dispose() {
    // Restore to portrait orientation
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    _pageController.dispose();
    _currentPageNotifier.dispose();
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
          if (widget.images.isEmpty) {
            Get.snackbar('Error', 'No slides to bookmark.',
                backgroundColor: ColorSys.primary, colorText: Colors.white);
            return;
          }
          _bookmarkController.saveBookmark(
            contentId: widget.contentId,
            type: 'presentation',
            moduleNumber: widget.moduleNumber,
            title: widget.title,
            data: ContentData(images: widget.images),
          );
        },
        showBookmark: true,
        onBackPressed: _saveProgressAndExit,
      ),
      body: widget.images.isEmpty
          ? Center(
              child: Text(
                'No slides available',
                style: TextStyle(color: ColorSys.primary, fontSize: 18),
              ),
            )
          : Stack(
              children: [
                PageView.builder(
                  physics: NeverScrollableScrollPhysics(),
                  controller: _pageController,
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.images.length,
                  itemBuilder: (context, index) {
                    return PhotoView(
                      imageProvider: AssetImage(widget.images[index]),
                      minScale: PhotoViewComputedScale.contained * 0.5,
                      maxScale: PhotoViewComputedScale.covered * 2.0,
                      initialScale: PhotoViewComputedScale.contained,
                      backgroundDecoration: const BoxDecoration(
                        color: Colors.white,
                      ),
                      loadingBuilder: (context, event) => Center(
                        child: CircularProgressIndicator(
                          color: ColorSys.primary,
                          value: event == null
                              ? 0
                              : event.cumulativeBytesLoaded /
                                  event.expectedTotalBytes!,
                        ),
                      ),
                      errorBuilder: (context, error, stackTrace) => Container(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Failed to load image',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: ValueListenableBuilder<int>(
                    valueListenable: _currentPageNotifier,
                    builder: (context, currentPage, child) {
                      return LinearProgressIndicator(
                        value: widget.images.isEmpty
                            ? 0
                            : (currentPage + 1) / widget.images.length,
                        backgroundColor: Colors.grey.shade300,
                        color: ColorSys.primary,
                        minHeight: 5,
                      );
                    },
                  ),
                ),
                Positioned(
                  left: 10,
                  top: 0,
                  bottom: 0,
                  child: ValueListenableBuilder<int>(
                    valueListenable: _currentPageNotifier,
                    builder: (context, currentPage, child) {
                      return currentPage > 0
                          ? IconButton(
                              icon: Icon(Icons.arrow_back,
                                  color: ColorSys.primary, size: 40),
                              onPressed: () {
                                _pageController.previousPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              },
                            )
                          : const SizedBox.shrink();
                    },
                  ),
                ),
                Positioned(
                  right: 10,
                  top: 0,
                  bottom: 0,
                  child: ValueListenableBuilder<int>(
                    valueListenable: _currentPageNotifier,
                    builder: (context, currentPage, child) {
                      return currentPage < widget.images.length - 1
                          ? IconButton(
                              icon: Icon(Icons.arrow_forward,
                                  color: ColorSys.primary, size: 40),
                              onPressed: () {
                                _pageController.nextPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              },
                            )
                          : const SizedBox.shrink();
                    },
                  ),
                ),
                Positioned(
                  bottom: 20,
                  right: 20,
                  child: ValueListenableBuilder<int>(
                    valueListenable: _currentPageNotifier,
                    builder: (context, currentPage, child) {
                      return currentPage == widget.images.length - 1
                          ? ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ColorSys.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 10),
                              ),
                              onPressed: _saveProgressAndExit,
                              child: const Text(
                                'Continue',
                                style: TextStyle(fontSize: 16),
                              ),
                            )
                          : const SizedBox.shrink();
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
