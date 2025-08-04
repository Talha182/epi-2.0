// ignore_for_file: library_private_types_in_public_api, deprecated_member_use, avoid_print, file_names

import 'dart:async';

import 'package:epi/controllers/bookmark_controller.dart';
import 'package:epi/widgets/customAppBar.dart';
import 'package:epi/widgets/custom_showcase.dart';
import 'package:epi/widgets/myCustomButton.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/content_model.dart';
import '../../utils/ColorsSys.dart';
import 'package:get_storage/get_storage.dart';
import '../contents/content_controller.dart';

class HotspotScreen extends StatefulWidget {
  final ContentData contentData;
  final int contentId;
  final String moduleNumber;
  final String title;

  const HotspotScreen({
    super.key,
    required this.contentData,
    required this.contentId,
    required this.moduleNumber,
    required this.title
  });

  @override
  _HotspotScreenState createState() => _HotspotScreenState();
}

class _HotspotScreenState extends State<HotspotScreen> with TickerProviderStateMixin {
  final _contentController = Get.find<ContentController>();
  final box = GetStorage();
  int? selectedSpotIndex;
  int currentImageIndex = 0;
  Set<int> clickedSpots = {};
  int totalSpots = 0;
  int totalClickedSpots = 0;
  int nextActiveSpot = 0; // Track which spot should be active next
  bool _hasShownCompletionMessage = false; // ✅ Prevent multiple completion messages

  final GlobalKey _hotspotShowcaseKey = GlobalKey();
  Size? _imageSize;
  final GlobalKey _imageKey = GlobalKey();

  // Animation controller for pulsing effect
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    totalSpots = widget.contentData.spotImages!
        .fold(0, (sum, img) => sum + img.positions.length);

    // Initialize pulse animation
    _pulseController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.5,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    // Start pulsing animation
    _pulseController.repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadImageSize();
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _loadImageSize() async {
    final imageProvider =
    AssetImage(widget.contentData.spotImages![currentImageIndex].imageUrl);
    final completer = Completer<Size>();
    final imageStream = imageProvider.resolve(ImageConfiguration());
    ImageStreamListener? imageStreamListener;
    imageStreamListener = ImageStreamListener(
          (ImageInfo info, bool synchronousCall) {
        completer.complete(
            Size(info.image.width.toDouble(), info.image.height.toDouble()));
        imageStream.removeListener(imageStreamListener!);
      },
    );
    imageStream.addListener(imageStreamListener);
    _imageSize = await completer.future;
    setState(() {});
  }

  void togglePopup(int index, String title, String description) {
    // Only allow clicking if this spot is unlocked (either active or already clicked)
    if (index > nextActiveSpot) {
      return;
    }

    // If this is a new spot being clicked for the first time
    if (!clickedSpots.contains(index)) {
      setState(() {
        clickedSpots.add(index);
        totalClickedSpots++;
        // Only increment nextActiveSpot if this was the active spot
        if (index == nextActiveSpot) {
          nextActiveSpot++; // Move to next spot
        }
      });

      // ✅ Update progress after clicking a spot (auto-completes at 100%)
      _updateProgress();
    }

    Get.defaultDialog(
      title: title,
      titleStyle: TextStyle(
        fontFamily: "UrduType",
        color: ColorSys.primary,
        fontSize: 20,
      ),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(Get.context!).size.height * 0.6,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  description,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(fontSize: 18, fontFamily: "UrduType"),
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: MyCustomButton(
                    title: "Close",
                    onPressed: () {
                      Get.back();
                    }),
              )
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  // ✅ Method to update progress with auto-completion
  void _updateProgress() {
    double progressPercentage = getProgress();
    _contentController.updateContentProgress(widget.contentId, progressPercentage);

    // ✅ Show completion message when reaching 100% (only once)
    if (progressPercentage >= 100.0 && !_hasShownCompletionMessage) {
      _hasShownCompletionMessage = true;
      _showCompletionMessage();
    }
  }

  // ✅ Show completion message
  void _showCompletionMessage() {
    Get.snackbar(
      'Congratulations!',
      'You have completed all hotspots!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
    );
  }

  void showNextImage() async {
    if (currentImageIndex < widget.contentData.spotImages!.length - 1) {
      setState(() {
        currentImageIndex++;
        clickedSpots.clear();
        selectedSpotIndex = null;
        nextActiveSpot = 0; // Reset to first spot for new image
        _loadImageSize();
      });

      // ✅ Update progress when moving to next image
      _updateProgress();
    } else {
      // ✅ On last image, ensure progress is updated before exiting
      _updateProgress();
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  bool allSpotsClicked() {
    final currentSpots =
        widget.contentData.spotImages![currentImageIndex].positions.length;
    return clickedSpots.length == currentSpots;
  }

  double getProgress() {
    return totalSpots == 0 ? 0 : (totalClickedSpots / totalSpots) * 100;
  }

  // ✅ Simplified exit handler
  Future<void> _handleExit() async {
    _updateProgress(); // Update progress before exit
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final spotImage = widget.contentData.spotImages![currentImageIndex];
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    final BookmarkController _bookmarkController = Get.find();

    return WillPopScope(
      // Handle back button press
      onWillPop: () async {
        _updateProgress(); // ✅ Update progress on back
        return true; // Allow default back behavior
      },
      child: Scaffold(
        appBar: CustomAppBar(
          showBackButton: true,
          title: widget.moduleNumber,
          showBookmark: true,
          showcaseKeys: [_hotspotShowcaseKey],
          showProfileImage: true,
          onBackPressed: () {
            _updateProgress(); // ✅ Update progress on custom back
            Get.back();
          },
          onBookmarkPressed: () {
            _bookmarkController.saveBookmark(
              contentId: widget.contentId,
              type: 'spotImage',
              moduleNumber: widget.moduleNumber,
              title: widget.title,
              data: ContentData(spotImages: widget.contentData.spotImages),
            );
          },
        ),
        body: SafeArea(
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (TapDownDetails details) {
                    if (_imageSize == null) return;

                    RenderBox imageBox = _imageKey.currentContext!
                        .findRenderObject() as RenderBox;
                    Offset imageOffset = imageBox.localToGlobal(Offset.zero);
                    Size renderedSize = imageBox.size;

                    double tapX = details.globalPosition.dx - imageOffset.dx;
                    double tapY = details.globalPosition.dy - imageOffset.dy;

                    double relativeX =
                        tapX / renderedSize.width * _imageSize!.width;
                    double relativeY =
                        tapY / renderedSize.height * _imageSize!.height;

                    print(
                        "Tapped at image coords: x = $relativeX, y = $relativeY");
                  },
                  onTap: () {
                    if (selectedSpotIndex != null) {
                      setState(() {
                        selectedSpotIndex = null;
                      });
                    }
                  },
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          spotImage.imageUrl,
                          fit: BoxFit.fill,
                          key: _imageKey,
                        ),
                      ),
                      if (_imageSize != null)
                        ...spotImage.positions.asMap().entries.map((entry) {
                          int index = entry.key;
                          var position = entry.value;

                          RenderBox imageBox = _imageKey.currentContext!
                              .findRenderObject() as RenderBox;
                          Size renderedSize = imageBox.size;
                          double posX = (position.x / _imageSize!.width) *
                              renderedSize.width;
                          double posY = (position.y / _imageSize!.height) *
                              renderedSize.height;

                          bool isClicked = clickedSpots.contains(index);
                          bool isActive = index == nextActiveSpot;
                          bool isUnlocked = index <= nextActiveSpot;
                          bool isDisabled = index > nextActiveSpot;

                          Widget hotspot = GestureDetector(
                            onTap: isUnlocked ? () {
                              togglePopup(index, position.title, position.description);
                            } : null,
                            child: AnimatedBuilder(
                              animation: _pulseAnimation,
                              builder: (context, child) {
                                double scale = isActive ? _pulseAnimation.value : 1.0;
                                return Transform.scale(
                                  scale: scale,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Container(
                                        width: screenWidth * 0.08,
                                        height: screenWidth * 0.08,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: isClicked
                                                ? Colors.green
                                                : isActive
                                                ? ColorSys.primary
                                                : ColorSys.gray,
                                            width: 3,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        width: screenWidth * 0.05,
                                        height: screenWidth * 0.05,
                                        decoration: BoxDecoration(
                                          color: isClicked
                                              ? Colors.green
                                              : isActive
                                              ? ColorSys.primary
                                              : ColorSys.gray,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      // Add pulsing ring for active spot
                                      if (isActive && !isClicked)
                                        Container(
                                          width: screenWidth * 0.12,
                                          height: screenWidth * 0.12,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: ColorSys.primary.withOpacity(0.3),
                                              width: 2,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          );

                          if (index == 0) {
                            hotspot = CustomShowcase(
                              description:
                              "Ooo circles! Tap them, magic happens! (Not real magic, but kinda...)",
                              showcaseKey: _hotspotShowcaseKey,
                              isRound: true,
                              imageIndex: 5,
                              overlayPadding: const EdgeInsets.all(8),
                              child: hotspot,
                            );
                          }

                          return Positioned(
                            left: posX - (screenWidth * 0.04),
                            top: posY - (screenWidth * 0.04),
                            child: hotspot,
                          );
                        }),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 20,
                right: 20,
                bottom: screenHeight * 0.05,
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    allSpotsClicked()
                        ? ElevatedButton(
                      onPressed: showNextImage,
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        backgroundColor: ColorSys.primary,
                        padding: EdgeInsets.symmetric(
                            horizontal: screenWidth * 0.15,
                            vertical: screenHeight * 0.015),
                      ),
                      child: Text(
                        currentImageIndex < widget.contentData.spotImages!.length - 1
                            ? 'Continue'
                            : 'Complete', // ✅ Show "Complete" on last image
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: Colors.white),
                      ),
                    )
                        : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        widget.contentData.spotImages!.length,
                            (index) => Container(
                          margin: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.01),
                          width: currentImageIndex == index
                              ? screenWidth * 0.03
                              : screenWidth * 0.02,
                          height: currentImageIndex == index
                              ? screenWidth * 0.03
                              : screenWidth * 0.02,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: currentImageIndex == index
                                ? ColorSys.primary
                                : ColorSys.gray,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}