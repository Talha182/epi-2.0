// ignore_for_file: deprecated_member_use, avoid_print

import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:epi/controllers/bookmark_controller.dart';
import 'package:epi/models/content_model.dart';
import 'package:epi/widgets/customAppBar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/knob_game_controller.dart';
import '../../floor/Entities/dd_entity.dart';
import '../../utils/ColorsSys.dart';
import 'dart:ui' as ui;

import '../../widgets/myCustomButton.dart';
import 'dart:math' as math;

import '../contents/content_controller.dart';
class ColdChainGame extends StatefulWidget {
  final String title;
  final int contentId;
  final String moduleNumber;
  final List<DragAndDropGameItem> gameItems;

  const ColdChainGame({
    super.key,
    required this.title,
    required this.contentId,
    required this.moduleNumber,
    required this.gameItems,
  });

  @override
  State<ColdChainGame> createState() => _ColdChainGameState();
}

class _ColdChainGameState extends State<ColdChainGame> {
  List<int?> droppedItems = List.filled(8, null);
  late List<int> availableItems;
  int overallTries = 3;
  int? currentDragItem;
  late Map<int, int> sectionMapping;
  late List<Offset> points;
  final PageController _pageController = PageController();
  int _currentPage = 0;
  int? _highlightedPointIndex;
  late List<ui.Image?> loadedImages;

  // ✅ Auto-completion variables
  final ContentController _contentController = Get.find<ContentController>();
  bool _hasShownCompletionMessage = false;

  bool get allItemsPlaced => availableItems.isEmpty;

  @override
  void initState() {
    super.initState();
    availableItems = List.generate(widget.gameItems.length, (index) => index);
    sectionMapping = {
      for (var i = 0; i < widget.gameItems.length; i++)
        i: widget.gameItems[i].correctTileIndex
    };
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _showInstructionDialog(context);
      }
    });
    loadedImages = List.filled(widget.gameItems.length, null);
    _loadImages();
  }

  // ✅ Method to update progress with auto-completion
  void _updateProgress(double progressPercentage) {
    double existingProgress = _contentController.getContentProgress(
        widget.contentId);

    if (progressPercentage > existingProgress) {
      _contentController.updateContentProgress(
          widget.contentId, progressPercentage);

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
      'You have completed the cold chain game!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
    );
  }

  // ✅ Calculate progress based on correctly placed items
  double _calculateProgress() {
    int correctlyPlaced = 0;
    for (int i = 0; i < droppedItems.length; i++) {
      if (droppedItems[i] != null && sectionMapping[droppedItems[i]!] == i) {
        correctlyPlaced++;
      }
    }
    return (correctlyPlaced / widget.gameItems.length) * 100;
  }

  void _calculatePoints(Size size) {
    // Calculate responsive points with y-coordinates shifted lower
    final width = size.width;
    final height = size.height;
    points = [
      Offset(width * 0.80, height * 0.08),
      Offset(width * 0.55, height * 0.15),
      Offset(width * 0.18, height * 0.09),
      Offset(width * 0.19, height * 0.21),
      Offset(width * 0.45, height * 0.27),
      Offset(width * 0.78, height * 0.30),
      Offset(width * 0.53, height * 0.40),
      Offset(width * 0.15, height * 0.38),
    ];
  }

  void _showInstructionDialog(BuildContext context) {
    final screenSize = MediaQuery
        .of(context)
        .size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;
    final dialogHeight = screenHeight * 0.3;
    final birdSize = screenWidth * 0.35;
    final appTheme = Theme
        .of(context)
        .textTheme;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Colors.transparent,
          child: Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              Container(
                width: screenWidth * 0.8,
                height: dialogHeight,
                padding: EdgeInsets.fromLTRB(
                    screenWidth * 0.05,
                    birdSize / 2 + screenHeight * 0.03,
                    screenWidth * 0.05,
                    screenHeight * 0.01),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              "آپ کے پاس 3 کوششیں ہیں!",
                              style: appTheme.bodyLarge?.copyWith(
                                color: ColorSys.primary,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'UrduType',
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: screenHeight * 0.01),
                            Text(
                              "اس چیلنج کو مکمل کرنے کے لئے آپ کے پاس 3 کوششیں ہیں۔ انہیں دانشمندی سے استعمال کریں!",
                              style: appTheme.labelMedium?.copyWith(
                                color: ColorSys.primary,
                                fontFamily: 'UrduType',
                              ),
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: screenHeight * 0.01),
                      child: MyCustomButton(
                        title: "Continue",
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: -birdSize / 2,
                child: Image.asset(
                  "assets/images/three-attempts.png",
                  width: birdSize,
                  height: birdSize,
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _loadImages() async {
    for (int i = 0; i < widget.gameItems.length; i++) {
      try {
        final imageProvider = AssetImage(widget.gameItems[i].imageUrl);
        final completer = Completer<ui.Image>();
        final imageStream = imageProvider.resolve(ImageConfiguration());
        ImageStreamListener? imageStreamListener;
        imageStreamListener = ImageStreamListener(
              (ImageInfo info, bool synchronousCall) {
            completer.complete(info.image);
            imageStream.removeListener(imageStreamListener!);
          },
          onError: (exception, stackTrace) {
            print(
                'Error loading image ${widget.gameItems[i]
                    .imageUrl}: $exception');
            completer.completeError(exception, stackTrace);
          },
        );
        imageStream.addListener(imageStreamListener);
        loadedImages[i] = await completer.future;
        if (mounted) {
          setState(() {});
        }
      } catch (e) {
        print('Failed to load image ${widget.gameItems[i].imageUrl}: $e');
        loadedImages[i] = null;
        if (mounted) {
          setState(() {});
        }
      }
    }
  }

  void _nextPage() {
    if (_currentPage < availableItems.length - 1) {
      _currentPage++;
      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _currentPage--;
      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _handleDrop(int pointIndex, int itemIndex) {
    setState(() {
      droppedItems[pointIndex] = itemIndex;
      availableItems.remove(itemIndex);
      _highlightedPointIndex = null;
    });

    // ✅ Update progress when item is dropped
    double progress = _calculateProgress();
    _updateProgress(progress);
  }

  void _showAttemptsWarningDialog(BuildContext context, int remainingTries) {
    final screenSize = MediaQuery
        .of(context)
        .size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;
    final dialogHeight = screenHeight * 0.3;
    final birdSize = screenWidth * 0.35;
    final appTheme = Theme
        .of(context)
        .textTheme;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Colors.transparent,
          child: Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              Container(
                width: screenWidth * 0.8,
                height: dialogHeight,
                padding: EdgeInsets.fromLTRB(
                    screenWidth * 0.05,
                    birdSize / 2 + screenHeight * 0.03,
                    screenWidth * 0.05,
                    screenHeight * 0.01),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text("!$remainingTries کوششیں باقی ہیں",
                                style: appTheme.bodyLarge?.copyWith(
                                  color: ColorSys.primary,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'UrduType',
                                ),
                                textAlign: TextAlign.center,
                                textDirection: TextDirection.ltr),
                            SizedBox(height: screenHeight * 0.01),
                            Text(
                              "کچھ آئٹمز غلط جگہ پر رکھے گئے ہیں۔ دوبارہ کوشش کریں!",
                              style: appTheme.labelMedium?.copyWith(
                                color: ColorSys.primary,
                                fontFamily: 'UrduType',
                              ),
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.ltr,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: screenHeight * 0.01),
                      child: MyCustomButton(
                        title: "Try Again",
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: -birdSize / 2,
                child: Image.asset(
                  "assets/images/three-attempts.png",
                  width: birdSize,
                  height: birdSize,
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleContinue() {
    setState(() {
      bool allCorrectlyPlaced = true;
      for (int i = 0; i < droppedItems.length; i++) {
        if (droppedItems[i] != null && sectionMapping[droppedItems[i]!] != i) {
          allCorrectlyPlaced = false;
          break;
        }
      }

      if (allCorrectlyPlaced) {
        // ✅ Update progress to 100% on successful completion
        _updateProgress(100.0);

        Get.off(() =>
            ResultScreen(
              xpEarned: 1000,
              contentId: widget.contentId,
            ));
      } else if (overallTries > 0) {
        overallTries--;
        List<int> itemsToReturn = [];
        for (int i = 0; i < droppedItems.length; i++) {
          if (droppedItems[i] != null) {
            if (sectionMapping[droppedItems[i]!] != i) {
              itemsToReturn.add(droppedItems[i]!);
              droppedItems[i] = null;
            }
          }
        }
        availableItems.addAll(itemsToReturn);

        // ✅ Update progress based on correctly placed items after failed attempt
        double progress = _calculateProgress();
        _updateProgress(progress);

        if (overallTries > 0) {
          _showAttemptsWarningDialog(context, overallTries);
        } else {
          // ✅ Update progress even on failure (partial completion)
          double finalProgress = _calculateProgress();
          _updateProgress(finalProgress);

          Get.off(() =>
              ResultScreen(
                xpEarned: 0,
                contentId: widget.contentId,
              ));
        }
      }
    });
  }

  // ✅ Handle back button with progress save
  void _handleBackPressed() {
    double progress = _calculateProgress();
    _updateProgress(progress);
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery
        .of(context)
        .size;
    final containerHeight = size.height * 0.20;
    final iconContainerSize = size.width * 0.30;
    final draggableAreaHeight = size.height * 0.65;
    final dragTargetSize = size.width * 0.1;
    _calculatePoints(size); // Calculate points based on screen size
    final BookmarkController _bookmarkController = Get.find();

    return Scaffold(
      appBar: CustomAppBar(
        showBackButton: true,
        showBookmark: true,
        title: widget.moduleNumber,
        onBackPressed: _handleBackPressed,
        // ✅ Use updated back handler
        onBookmarkPressed: () {
          _bookmarkController.saveBookmark(
            contentId: widget.contentId,
            type: "dragAndDrop",
            title: widget.title,
            moduleNumber: widget.moduleNumber,
            data: ContentData(dragAndDropGameItems: widget.gameItems),
          );
        },
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ✅ Add progress indicator
            Padding(
              padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Progress",
                        style: Theme
                            .of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(
                          color: ColorSys.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Obx(() {
                        double progress = _contentController.getContentProgress(
                            widget.contentId);
                        return Text(
                          "${progress.toStringAsFixed(0)}%",
                          style: Theme
                              .of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                            color: ColorSys.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      }),
                    ],
                  ),
                  SizedBox(height: size.height * 0.005),
                  Obx(() {
                    double progress = _contentController.getContentProgress(
                        widget.contentId);
                    return LinearProgressIndicator(
                      value: progress / 100,
                      backgroundColor: ColorSys.primaryLight,
                      color: ColorSys.primary,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(10),
                    );
                  }),
                  SizedBox(height: size.height * 0.01),
                ],
              ),
            ),

            SizedBox(
              height: containerHeight,
              child: Stack(
                children: [
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: ColorSys.primaryLight,
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(12),
                          topLeft: Radius.circular(12),
                        ),
                      ),
                      height: containerHeight * 0.5,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: _prevPage,
                        child: Container(
                          margin: EdgeInsets.symmetric(
                              horizontal: size.width * 0.05),
                          padding: EdgeInsets.all(size.width * 0.02),
                          decoration: BoxDecoration(
                            color: ColorSys.secondaryLight,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.arrow_back_ios_rounded,
                            size: size.width * 0.04,
                            color: ColorSys.primary,
                          ),
                        ),
                      ),
                      Container(
                        width: size.width * 0.37,
                        height: iconContainerSize * 1.3,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: ColorSys.primary,
                            width: size.width * 0.005,
                          ),
                          borderRadius:
                          BorderRadius.circular(size.width * 0.03),
                          color: Colors.white,
                        ),
                        child: PageView.builder(
                          controller: _pageController,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: availableItems.length,
                          onPageChanged: (index) {
                            setState(() {
                              _currentPage = index;
                            });
                          },
                          itemBuilder: (context, index) {
                            int itemId = availableItems[index];
                            final item = widget.gameItems[itemId];
                            return Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Draggable<int>(
                                  data: itemId,
                                  dragAnchorStrategy:
                                      (draggable, context, position) {
                                    final RenderBox renderObject =
                                    context.findRenderObject() as RenderBox;
                                    final size = renderObject.size;
                                    return Offset(
                                        size.width / 2, size.height / 2);
                                  },
                                  feedbackOffset: Offset(
                                      -size.width * 0.1, -size.width * 0.1),
                                  onDragStarted: () {
                                    setState(() {
                                      currentDragItem = itemId;
                                    });
                                  },
                                  onDraggableCanceled: (velocity, offset) {
                                    setState(() {
                                      _highlightedPointIndex = null;
                                    });
                                    currentDragItem = null;
                                  },
                                  onDragCompleted: () {
                                    setState(() {
                                      _highlightedPointIndex = null;
                                    });
                                    currentDragItem = null;
                                  },
                                  feedback: Material(
                                    color: Colors.transparent,
                                    child: DraggableImageCard(
                                      imageUrl: item.imageUrl,
                                      title: item.title,
                                      isFeedback: true,
                                    ),
                                  ),
                                  childWhenDragging: Opacity(
                                    opacity: 0.3,
                                    child: DraggableImageCard(
                                      imageUrl: item.imageUrl,
                                      title: item.title,
                                    ),
                                  ),
                                  child: DraggableImageCard(
                                    imageUrl: item.imageUrl,
                                    title: item.title,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      GestureDetector(
                        onTap: _nextPage,
                        child: Container(
                          margin: EdgeInsets.symmetric(
                              horizontal: size.width * 0.05),
                          padding: EdgeInsets.all(size.width * 0.02),
                          decoration: BoxDecoration(
                            color: ColorSys.secondaryLight,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: size.width * 0.04,
                            color: ColorSys.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: size.height * 0.03),
            Text("مندرجہ بالا تصویروں کو کولڈ چین کے مطابق ترتیب دیں۔",
                style: Theme
                    .of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(
                    fontFamily: "UrduType", color: ColorSys.primary)),
            Expanded(
              child: Stack(
                children: [
                  CustomPaint(
                    size: Size(size.width, draggableAreaHeight),
                    painter: PathPainter(
                      droppedItems: droppedItems,
                      gameItems: widget.gameItems,
                      points: points,
                      highlightedPointIndex: _highlightedPointIndex,
                      loadedImages: loadedImages,
                    ),
                  ),
                  for (int i = 0; i < points.length; i++)
                    Positioned(
                      left: points[i].dx - (dragTargetSize * 1.5),
                      top: points[i].dy - (dragTargetSize * 1.5),
                      child: DragTarget<int>(
                        onWillAccept: (data) {
                          setState(() {
                            _highlightedPointIndex = i;
                          });
                          return droppedItems[i] == null;
                        },
                        onAccept: (data) {
                          _handleDrop(i, data);
                        },
                        onLeave: (data) {
                          setState(() {
                            _highlightedPointIndex = null;
                          });
                        },
                        builder: (context, candidateData, rejectedData) {
                          return Container(
                            width: dragTargetSize * 3,
                            height: dragTargetSize * 3,
                            color: Colors.transparent,
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(size.width * 0.03),
              child: ElevatedButton(
                onPressed: allItemsPlaced ? _handleContinue : null,
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, size.height * 0.05),
                  backgroundColor:
                  allItemsPlaced ? ColorSys.primary : Colors.grey,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'جاری رکھیں',
                  style: Theme
                      .of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(
                    color: Colors.white,
                    fontFamily: 'UrduType',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
void _showAttemptsWarningDialog(BuildContext context, int remainingAttempts) {
  final screenSize = MediaQuery.of(context).size;
  final screenWidth = screenSize.width;

  // Define min and max width constraints, ensuring max is never less than min
  final double minWidth = 200.0;
  final double maxWidth = max(minWidth, screenWidth * 0.70);
  final double dialogWidth = max(minWidth, min(maxWidth, screenWidth * 0.70));

  final double birdSize = screenWidth * 0.20;
  final String imagePath = remainingAttempts == 2
      ? "assets/images/two-attempts.png"
      : "assets/images/one-attempt.png";

  // Get the app theme
  final TextTheme appTheme = Theme.of(context).textTheme;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              width: dialogWidth,
              constraints: BoxConstraints(
                minWidth: minWidth,
                maxWidth: maxWidth,
              ),
              padding: EdgeInsets.fromLTRB(20, birdSize / 2 + 20, 20, 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "You Have $remainingAttempts attempt${remainingAttempts > 1 ? 's' : ''}!",
                    style: appTheme.bodyLarge?.copyWith(
                      color: ColorSys.primary,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: "Careful! You have ",
                          style: appTheme.labelSmall?.copyWith(
                                color: ColorSys.primary,
                              ) ??
                              TextStyle(color: Colors.black),
                        ),
                        TextSpan(
                            text: "$remainingAttempts ",
                            style: appTheme.labelSmall?.copyWith(
                              color: ColorSys.primary,
                              fontWeight: FontWeight.bold,
                            )),
                        TextSpan(
                          text:
                              "attempt${remainingAttempts > 1 ? 's' : ''} left!\n",
                          style: appTheme.labelSmall?.copyWith(
                                color: ColorSys.primary,
                              ) ??
                              TextStyle(color: Colors.black),
                        ),
                        TextSpan(
                            text:
                                "Place the item correctly to avoid losing more attempts.",
                            style: appTheme.labelSmall?.copyWith(
                              color: ColorSys.primary,
                            )),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  MyCustomButton(
                    title: "Got it",
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Positioned(
              top: -birdSize / 2,
              child: Image.asset(
                imagePath,
                width: birdSize * 1.2,
                height: birdSize * 1.2,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      );
    },
  );
}

class DraggableImageCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final bool isFeedback;

  const DraggableImageCard({
    super.key,
    required this.imageUrl,
    required this.title,
    this.isFeedback = false,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    double cardWidth = size.width * 0.35;
    double cardHeight = size.height * 0.07; // Reduced height
    double imageSize = size.width * 0.20; // Increased image size
    double titlePadding = size.width * 0.01;

    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: size.width * 0.02,
          vertical: size.height * 0.01), // ✅ horizontal padding
      child: Center(
        child: SizedBox(
          width: cardWidth,
          height: cardHeight + imageSize * 0.3,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: cardHeight,
                child: Container(
                  decoration: BoxDecoration(
                    color: ColorSys.primaryLight,
                    borderRadius: BorderRadius.circular(cardWidth * 0.10),
                  ),
                ),
              ),
              Positioned(
                top: -imageSize * 0.5,
                left: (cardWidth - imageSize) / 2,
                child: SizedBox(
                  height: imageSize,
                  width: imageSize,
                  child: Image.asset(
                    imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(Icons.error,
                          size: imageSize * 0.7, color: Colors.white);
                    },
                  ),
                ),
              ),
              Positioned(
                bottom: 10,
                left: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: titlePadding,
                    vertical: titlePadding * 0.5,
                  ),
                  decoration: BoxDecoration(
                    color: ColorSys.primary,
                    borderRadius: BorderRadius.circular(cardWidth * 0.5),
                  ),
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PathPainter extends CustomPainter {
  final List<int?> droppedItems;
  final List<DragAndDropGameItem> gameItems;
  final List<Offset> points;
  final int? highlightedPointIndex;
  final List<ui.Image?> loadedImages;

  PathPainter({
    required this.droppedItems,
    required this.gameItems,
    required this.points,
    required this.highlightedPointIndex,
    required this.loadedImages,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paintLines = Paint()
      ..color = ColorSys.primary
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    final path = Path();
    if (points.isNotEmpty) {
      path.moveTo(points[0].dx, points[0].dy);
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
    }

    const dashWidth = 6.0;
    const gapWidth = 4.0;
    final dashedPath = _createDashedPath(path, dashWidth, gapWidth);
    canvas.drawPath(dashedPath, paintLines);

    for (int i = 0; i < points.length; i++) {
      Paint paint = Paint()
        ..color = (i == highlightedPointIndex)
            ? ColorSys.primaryLight
            : ColorSys.primary
        ..style = PaintingStyle.fill;

      canvas.drawCircle(points[i], 15.0, paint);

      // Draw point numbers correctly centered
      final textSpan = TextSpan(
        text: '${i + 1}',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout(); // Important for correct dimensions

      final textX = points[i].dx - textPainter.width / 2;
      final textY = points[i].dy - textPainter.height / 2;

      textPainter.paint(canvas, Offset(textX, textY));

      if (droppedItems[i] != null) {
        final itemIndex = droppedItems[i]!;
        final image = loadedImages[itemIndex];
        _drawDraggableCard(canvas, points[i], gameItems[itemIndex], image);
      }
    }
  }

  void _drawDraggableCard(Canvas canvas, Offset position,
      DragAndDropGameItem item, ui.Image? image) {
    // Base constants
    const double cardHeight = 50;
    const double imageSize = 44;
    const double borderRadiusFactor = 0.15;
    const double titlePadding = 4.0;
    const double minWidth = 90; // Minimum card/text width

    // Measure text first to determine container size
    final textPainter = TextPainter(
      text: TextSpan(
        text: item.title,
        style: const TextStyle(
          fontSize: 10,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    textPainter.layout(maxWidth: minWidth * 1.5);

    final double textWidth = textPainter.width;

    // Calculate dynamic width: either text-based or minimum
    final double dynamicWidth =
        math.max(minWidth, textWidth + titlePadding * 4);

    // ───────── Draw main card ─────────
    final cardRRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: position,
        width: dynamicWidth,
        height: cardHeight,
      ),
      Radius.circular(dynamicWidth * borderRadiusFactor),
    );

    final cardPaint = Paint()..color = ColorSys.primaryLight;
    canvas.drawRRect(cardRRect, cardPaint);

    // ───────── Draw image above card ─────────
    final imagePosition = Offset(
      position.dx - (imageSize * 1.2) / 2,
      position.dy - cardHeight / 2 - imageSize * 0.6,
    );

    if (image != null) {
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        Rect.fromLTWH(
          imagePosition.dx,
          imagePosition.dy,
          imageSize * 1.2,
          imageSize * 1.2,
        ),
        Paint(),
      );
    } else {
      final errorPaint = Paint()..color = Colors.grey.withOpacity(0.5);
      canvas.drawRect(
        Rect.fromLTWH(
          imagePosition.dx,
          imagePosition.dy,
          imageSize * 1.2,
          imageSize * 1.2,
        ),
        errorPaint,
      );
    }

    // ───────── Draw text container below card ─────────
    final titleRRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(
          position.dx,
          position.dy + cardHeight / 2 + titlePadding,
        ),
        width: dynamicWidth,
        height: cardHeight * 0.4,
      ),
      Radius.circular(dynamicWidth * 0.2),
    );

    final titleBgPaint = Paint()..color = ColorSys.primary;
    canvas.drawRRect(titleRRect, titleBgPaint);

    // Layout text again with new max width
    textPainter.layout(maxWidth: dynamicWidth - titlePadding * 2);

    // Draw text centered
    textPainter.paint(
      canvas,
      Offset(
        position.dx - textPainter.width / 2,
        position.dy + cardHeight / 2 + titlePadding - textPainter.height / 2,
      ),
    );
  }

  Path _createDashedPath(Path source, double dashWidth, double gapWidth) {
    final dest = Path();
    for (final metric in source.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        dest.addPath(
          metric.extractPath(distance, distance + dashWidth),
          Offset.zero,
        );
        distance += dashWidth + gapWidth;
      }
    }
    return dest;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
