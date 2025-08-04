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
  bool _hasShownCompletionMessage = false; // ✅ Prevent multiple completion messages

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

      // ✅ Update progress as user navigates through slides
      _updateProgress();
    }
  }

  // ✅ Method to update progress with auto-completion
  void _updateProgress() {
    if (widget.images.isEmpty) return;

    double progressPercentage = (_currentPageNotifier.value + 1) / widget.images.length * 100;
    int? userId = box.read('userId');
    if (userId == null) return;

    double existingProgress = _contentController.getContentProgress(widget.contentId);

    // Only update if new progress is higher
    if (progressPercentage > existingProgress) {
      _contentController.updateContentProgress(widget.contentId, progressPercentage);

      // ✅ Show completion message when reaching 100% (only once)
      if (progressPercentage >= 100.0 && !_hasShownCompletionMessage) {
        _hasShownCompletionMessage = true;
        _showCompletionMessage();
      }
    }
  }

  // ✅ Show completion message
  void _showCompletionMessage() {
    Get.snackbar(
      'Congratulations!',
      'You have completed this presentation!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
    );
  }

  // ✅ Simplified exit method
  Future<void> _saveProgressAndExit() async {
    if (widget.images.isEmpty) {
      Get.snackbar('Error', 'No slides available to save progress.',
          backgroundColor: ColorSys.primary, colorText: Colors.white);
      return;
    }

    // ✅ Update progress one final time before exiting
    _updateProgress();
    Get.back();
  }

  // ✅ Method to go to next slide with progress update (RTL adjusted)
  void _nextSlide() {
    if (_currentPageNotifier.value < widget.images.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // ✅ On last slide, ensure completion and exit
      _updateProgress();
      _saveProgressAndExit();
    }
  }

  // ✅ Method to go to previous slide (RTL adjusted)
  void _previousSlide() {
    if (_currentPageNotifier.value > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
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
      // ✅ Keep CustomAppBar in LTR (exclude from RTL)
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
      // ✅ Apply RTL only to the body content
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: widget.images.isEmpty
            ? Center(
          child: Text(
            'No slides available',
            style: TextStyle(color: ColorSys.primary, fontSize: 18),
            textDirection: TextDirection.rtl, // ✅ Explicit RTL for text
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
                // ✅ Adjust index for RTL (reverse the images array)
                int rtlIndex = widget.images.length - 1 - index;
                return PhotoView(
                  imageProvider: AssetImage(widget.images[rtlIndex]),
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
                          textDirection: TextDirection.rtl, // ✅ RTL for error text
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
            // ✅ Left arrow now goes to next slide (RTL behavior)
            Positioned(
              left: 10,
              top: 0,
              bottom: 0,
              child: ValueListenableBuilder<int>(
                valueListenable: _currentPageNotifier,
                builder: (context, currentPage, child) {
                  return currentPage < widget.images.length - 1
                      ? IconButton(
                    icon: Icon(Icons.arrow_forward,
                        color: ColorSys.primary, size: 40),
                    onPressed: _nextSlide, // ✅ Left arrow = next in RTL
                  )
                      : const SizedBox.shrink();
                },
              ),
            ),
            // ✅ Right arrow now goes to previous slide (RTL behavior)
            Positioned(
              right: 10,
              top: 0,
              bottom: 0,
              child: ValueListenableBuilder<int>(
                valueListenable: _currentPageNotifier,
                builder: (context, currentPage, child) {
                  return currentPage > 0
                      ? IconButton(
                    icon: Icon(Icons.arrow_back,
                        color: ColorSys.primary, size: 40),
                    onPressed: _previousSlide, // ✅ Right arrow = previous in RTL
                  )
                      : const SizedBox.shrink();
                },
              ),
            ),
            // ✅ Show slide counter (positioned for RTL)
            Positioned(
              bottom: 20,
              right: 20, // ✅ Moved to right for RTL
              child: ValueListenableBuilder<int>(
                valueListenable: _currentPageNotifier,
                builder: (context, currentPage, child) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '${currentPage + 1} / ${widget.images.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      textDirection: TextDirection.rtl, // ✅ RTL for counter
                    ),
                  );
                },
              ),
            ),
            // ✅ Complete button (positioned for RTL)
            Positioned(
              bottom: 20,
              left: 20, // ✅ Moved to left for RTL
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
                      'Complete', // ✅ You can change this to Arabic/Urdu text
                      style: TextStyle(fontSize: 16),
                      textDirection: TextDirection.rtl,
                    ),
                  )
                      : const SizedBox.shrink();
                },
              ),
            ),
            // ✅ Completion status overlay (positioned for RTL)
            Positioned(
              top: 60,
              left: 20, // ✅ Moved to left for RTL
              child: Obx(() {
                bool isCompleted = _contentController.isContentCompleted(widget.contentId);
                return isCompleted
                    ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    textDirection: TextDirection.rtl, // ✅ RTL for row
                    children: const [
                      Text(
                        'Completed', // ✅ You can change this to Arabic/Urdu text
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.check_circle, color: Colors.white, size: 16),
                    ],
                  ),
                )
                    : const SizedBox.shrink();
              }),
            ),
          ],
        ),
      ),
    );
  }
}