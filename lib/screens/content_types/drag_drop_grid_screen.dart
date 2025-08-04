// ignore_for_file: deprecated_member_use, library_private_types_in_public_api

import 'dart:ui' as ui;

import 'package:epi/controllers/knob_game_controller.dart';
import 'package:epi/widgets/myCustomButton.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'dart:math';
import 'dart:async';

import '../../models/isometric_game_model.dart';
import '../../utils/ColorsSys.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import '../contents/content_controller.dart';

class IsometricGameScreen extends StatefulWidget {
  final List<IsometricGameImage> gameImages;
  final int contentId;

  const IsometricGameScreen({super.key, required this.gameImages, required this.contentId});

  @override
  _IsometricGameScreenState createState() => _IsometricGameScreenState();
}

class _IsometricGameScreenState extends State<IsometricGameScreen> {
  final int rows = 5;
  final int cols = 5;
  final double tileSize = 55;
  Map<Point<int>, String> placedImages = {};
  Map<Point<int>, bool> correctPlacements = {};
  Map<Point<int>, Color> tileColors = {};
  int selectedImageIndex = 0;
  String? feedbackMessage;
  bool? isSuccess;
  late List<IsometricGameImage> draggableImages;
  Map<String, ui.Image> imageCache = {};
  final double imageScaleFactor = 1.2;

  // Add variables to track attempts
  int attemptsForCurrentIcon = 0;
  final int maxAttemptsPerIcon = 3;

  // Timer for feedback to clean up in dispose
  Timer? _feedbackTimer;

  // ✅ Auto-completion variables
  final ContentController _contentController = Get.find<ContentController>();
  bool _hasShownCompletionMessage = false;

  @override
  void initState() {
    super.initState();
    _preloadImages();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    final prePlacedImages =
    widget.gameImages.where((image) => image.isPrePlaced).toList();
    draggableImages =
        widget.gameImages.where((image) => !image.isPrePlaced).toList();

    placedImages.clear();
    correctPlacements.clear();

    for (var image in prePlacedImages) {
      final point = image.correctPosition;
      if (!placedImages.containsKey(point)) {
        placedImages[point] = image.imageUrl;
        correctPlacements[point] = true;
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _showInstructionDialog(context);
      }
    });

    setState(() {});
  }

  // ✅ Method to calculate progress based on correctly placed items
  double _calculateProgress() {
    int totalItems = widget.gameImages.where((image) => !image.isPrePlaced).length;
    int correctlyPlaced = correctPlacements.values.where((isCorrect) => isCorrect).length;
    // Subtract pre-placed items from correctly placed count
    int prePlacedCount = widget.gameImages.where((image) => image.isPrePlaced).length;
    correctlyPlaced -= prePlacedCount;

    if (totalItems == 0) return 100.0;
    return (correctlyPlaced / totalItems) * 100;
  }

  // ✅ Method to update progress with auto-completion
  void _updateProgress() {
    double progressPercentage = _calculateProgress();
    double existingProgress = _contentController.getContentProgress(widget.contentId);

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
      'You have completed the isometric game!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(16),
    );
  }

  // ✅ Handle back button with progress save
  void _handleBackPressed() {
    _updateProgress();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    Navigator.of(context).pop();
  }

// Define shared constants at the top of your widget/file:
  double minDialogWidth = 300.0;
  double maxDialogWidthFactor = 0.8; // 80% of screen width
  double birdSizeFactor = 0.25; // 25% of screen width for bird image

  void _showInstructionDialog(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    final double dialogHeight = screenHeight * 0.3;
    final double birdSize = screenWidth * 0.25;

    final appTheme = Theme.of(context).textTheme;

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
                padding: EdgeInsets.fromLTRB(20, birdSize / 2 + 30, 20, 10),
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
                              "You Have 3 Attempts!",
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
                                    text:
                                    "This vaccination session is incomplete—\n",
                                    style: appTheme.labelSmall?.copyWith(
                                      color: ColorSys.primary,
                                    ),
                                  ),
                                  TextSpan(
                                    text: "drag and drop ",
                                    style: appTheme.labelSmall?.copyWith(
                                      color: ColorSys.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  TextSpan(
                                    text: "the ",
                                    style: appTheme.labelSmall?.copyWith(
                                      color: ColorSys.primary,
                                    ),
                                  ),
                                  TextSpan(
                                    text: "THREE ",
                                    style: appTheme.labelSmall?.copyWith(
                                      color: ColorSys.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                    "missing items into the diagram. You have 3 attempts, so choose wisely!",
                                    style: appTheme.labelSmall?.copyWith(
                                      color: ColorSys.primary,
                                    ),
                                  ),
                                ],
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: MyCustomButton(
                        title: "Got it",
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

  void _showAttemptsWarningDialog(BuildContext context, int remainingAttempts) {
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;

    // Define min and max width constraints
    final double minWidth = 200.0;
    final double maxWidth = screenWidth * 0.45;
    final double dialogWidth = max(minWidth, min(maxWidth, screenWidth * 0.30));

    final double birdSize = screenWidth * 0.15;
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
          backgroundColor: Colors.white,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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

  Future<void> _preloadImages() async {
    for (var image in widget.gameImages) {
      final completer = Completer<ui.Image>();
      final imageProvider = AssetImage(image.imageUrl);
      final imageStream = imageProvider.resolve(ImageConfiguration());
      ImageStreamListener? imageStreamListener;
      imageStreamListener = ImageStreamListener(
            (ImageInfo info, bool synchronousCall) {
          completer.complete(info.image);
          imageStream.removeListener(imageStreamListener!);
        },
        onError: (exception, stackTrace) {
          completer.completeError(exception, stackTrace);
          debugPrint("Preload image error for ${image.imageUrl}: $exception");
        },
      );
      imageStream.addListener(imageStreamListener);
      try {
        imageCache[image.imageUrl] = await completer.future;
        if (mounted) {
          setState(() {});
        }
      } catch (e) {
        debugPrint("Failed to cache image ${image.imageUrl}: $e");
      }
    }
  }

  void resetGame() {
    setState(() {
      placedImages.clear();
      correctPlacements.clear();
      tileColors.clear();
      feedbackMessage = null;
      isSuccess = null;
      selectedImageIndex = 0;
      attemptsForCurrentIcon = 0;
      draggableImages =
          widget.gameImages.where((image) => !image.isPrePlaced).toList();

      final prePlacedImages =
      widget.gameImages.where((image) => image.isPrePlaced).toList();
      for (var image in prePlacedImages) {
        final point = image.correctPosition;
        placedImages[point] = image.imageUrl;
        correctPlacements[point] = true;
      }
    });
  }

  @override
  void dispose() {
    // Cancel the feedback timer to prevent setState after dispose
    _feedbackTimer?.cancel();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  bool isCorrectPosition(Point<int> point, String imagePath) {
    final correctImage = widget.gameImages.firstWhere(
          (image) => image.imageUrl == imagePath,
      orElse: () => IsometricGameImage(
          imageUrl: "", correctPosition: const Point(-1, -1), title: ''),
    );
    return correctImage.correctPosition == point;
  }

  void showFeedback(String message, bool success, Point<int> point) {
    if (!mounted) return;

    setState(() {
      feedbackMessage = message;
      isSuccess = success;
      tileColors[point] =
      success ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2);
    });

    _feedbackTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          feedbackMessage = null;
          isSuccess = null;
          tileColors[point] = Colors.transparent;
        });
      }
    });
  }

  void _placeIconInCorrectPosition(String imagePath) {
    final correctImage = widget.gameImages.firstWhere(
          (image) => image.imageUrl == imagePath,
      orElse: () => IsometricGameImage(
          title: '', imageUrl: "", correctPosition: const Point(-1, -1)),
    );
    final correctPoint = correctImage.correctPosition;

    setState(() {
      placedImages[correctPoint] = imagePath;
      correctPlacements[correctPoint] = true;
      draggableImages.removeWhere((image) => image.imageUrl == imagePath);
      showFeedback(
          "Placed in correct position automatically!", true, correctPoint);
      if (draggableImages.isEmpty) {
        selectedImageIndex = 0;
      } else if (selectedImageIndex >= draggableImages.length) {
        selectedImageIndex = draggableImages.length - 1;
      }
    });

    // ✅ Update progress when item is auto-placed
    _updateProgress();
  }

  void _checkGameCompletionAndNavigate() {
    if (draggableImages.isEmpty) {
      // ✅ Ensure 100% completion before navigation
      _updateProgress();

      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);

      Future.delayed(const Duration(seconds: 1), () {
        Get.off(() => ResultScreen(
          xpEarned: 1000,
          contentId: widget.contentId,
        ));
      });
    }
  }

  void _moveToNextIconOrEndGame() {
    setState(() {
      attemptsForCurrentIcon = 0;
      if (draggableImages.isNotEmpty) {
        selectedImageIndex = (selectedImageIndex + 1) % draggableImages.length;
      } else {
        selectedImageIndex = 0; // Reset to 0 when no items remain
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned(
            top: 20,
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back_ios_new_rounded,
                            color: ColorSys.primary),
                        onPressed: _handleBackPressed, // ✅ Use updated back handler
                      ),
                      Text(
                        "Session Arrangement",
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: ColorSys.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  // ✅ Add progress indicator
                  Obx(() {
                    double progress = _contentController.getContentProgress(widget.contentId);
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: ColorSys.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: ColorSys.primary, width: 1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            progress >= 100.0 ? Icons.check_circle : Icons.pie_chart,
                            color: ColorSys.primary,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "${progress.toStringAsFixed(0)}%",
                            style: TextStyle(
                              color: ColorSys.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 20, top: 50),
              child: SizedBox(
                width: cols * tileSize * 2,
                height: rows * tileSize,
                child: Stack(
                  children: [
                    CustomPaint(
                      size: Size(cols * tileSize * 2, rows * tileSize),
                      painter: IsometricGridPainter(
                          rows: rows, cols: cols, tileSize: tileSize),
                    ),
                    _buildTileTargets(),
                  ],
                ),
              ),
            ),
          ),
          _buildImageCarousel(),
          // ✅ Add completion status overlay
          if (draggableImages.isEmpty)
            Positioned(
              top: 100,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.check_circle, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Game Completed! ✨',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildImageCarousel() {
    return Positioned(
      bottom: 20,
      right: 10,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            color: ColorSys.primary,
            iconSize: 18,
            onPressed: draggableImages.isEmpty
                ? null
                : () {
              setState(() {
                selectedImageIndex =
                    (selectedImageIndex - 1 + draggableImages.length) %
                        draggableImages.length;
                attemptsForCurrentIcon = 0;
              });
            },
          ),
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Container(
                width: 130,
                height: 140,
                padding: const EdgeInsets.only(
                    top: 20, left: 10, right: 10, bottom: 20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: ColorSys.primary, width: 2),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 70,
                      decoration: BoxDecoration(
                        color: ColorSys.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          if (draggableImages.isNotEmpty &&
                              selectedImageIndex <
                                  draggableImages.length) // Add bounds check
                            Positioned(
                              top: -50,
                              left: 0,
                              right: 0,
                              child: Container(
                                width: 100,
                                height: 100,
                                color: Colors.transparent,
                                child: Draggable<String>(
                                  data: draggableImages[selectedImageIndex]
                                      .imageUrl,
                                  feedback: Material(
                                    color: Colors.transparent,
                                    child: Image.asset(
                                      draggableImages[selectedImageIndex]
                                          .imageUrl,
                                      width: 80,
                                      height: 80,
                                    ),
                                  ),
                                  childWhenDragging: Opacity(
                                    opacity: 0.5,
                                    child: Image.asset(
                                      draggableImages[selectedImageIndex]
                                          .imageUrl,
                                      width: 80,
                                      height: 80,
                                    ),
                                  ),
                                  child: Center(
                                    child: Image.asset(
                                      draggableImages[selectedImageIndex]
                                          .imageUrl,
                                      width: 80,
                                      height: 80,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          Positioned(
                            bottom: -10,
                            left: 0,
                            right: 0,
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 5),
                              decoration: BoxDecoration(
                                color: ColorSys.primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  draggableImages.isEmpty
                                      ? "All Complete!"
                                      : draggableImages[selectedImageIndex]
                                      .title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(color: Colors.white),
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
            ],
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios),
            color: ColorSys.primary,
            iconSize: 18,
            onPressed: draggableImages.isEmpty
                ? null
                : () {
              setState(() {
                selectedImageIndex =
                    (selectedImageIndex + 1) % draggableImages.length;
                attemptsForCurrentIcon = 0;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTileTargets() {
    return Stack(
      children: List.generate(rows * cols, (index) {
        final row = index ~/ cols;
        final col = index % cols;
        final point = Point(row, col);

        if (row == 0 && col == 0) return const SizedBox.shrink();

        final double isoX = cols * tileSize + (col - row) * tileSize;
        final double isoY = (col + row) * (tileSize / 2);

        return Positioned(
          left: isoX - tileSize,
          top: isoY,
          child: DragTarget<String>(
            builder: (context, candidateData, rejectedData) {
              return SizedBox(
                width: tileSize * 2,
                height: tileSize,
                child: CustomPaint(
                  size: Size(tileSize * 2, tileSize),
                  painter: IsometricTilePainter(
                    tileSize: tileSize,
                    isHighlighted: candidateData.isNotEmpty &&
                        !correctPlacements.containsKey(point),
                    tileColor: tileColors[point],
                    imagePath: placedImages[point],
                    imageCache: imageCache,
                    imageScaleFactor: imageScaleFactor,
                  ),
                ),
              );
            },
            onWillAccept: (data) {
              // Only block if the tile has a correct placement
              return !correctPlacements.containsKey(point);
            },
            onAccept: (String imagePath) {
              setState(() {
                bool isCorrect = isCorrectPosition(point, imagePath);

                if (isCorrect) {
                  placedImages[point] = imagePath;
                  correctPlacements[point] = true;
                  draggableImages
                      .removeWhere((image) => image.imageUrl == imagePath);
                  showFeedback("Correct placement! ✨", true, point);
                  _moveToNextIconOrEndGame();

                  // ✅ Update progress on correct placement
                  _updateProgress();

                  _checkGameCompletionAndNavigate();
                } else {
                  // Don't permanently place the image; just show feedback
                  attemptsForCurrentIcon++;
                  showFeedback("Try another position! 🤔", false, point);

                  int remainingAttempts =
                      maxAttemptsPerIcon - attemptsForCurrentIcon;
                  if (remainingAttempts == 2 || remainingAttempts == 1) {
                    _showAttemptsWarningDialog(context, remainingAttempts);
                  }

                  if (attemptsForCurrentIcon >= maxAttemptsPerIcon) {
                    _placeIconInCorrectPosition(imagePath);
                    _moveToNextIconOrEndGame();
                  }
                }
              });
            },
          ),
        );
      }).where((widget) => widget is! SizedBox).toList(),
    );
  }
}
class IsometricTilePainter extends CustomPainter {
  final double tileSize;
  final bool isHighlighted;
  final Color? tileColor;
  final String? imagePath;
  final Map<String, ui.Image> imageCache;
  final double imageScaleFactor;

  IsometricTilePainter({
    required this.tileSize,
    this.isHighlighted = false,
    this.tileColor,
    this.imagePath,
    required this.imageCache,
    this.imageScaleFactor = 0.9,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..style = PaintingStyle.fill;
    Path path = Path();
    path.moveTo(tileSize, 0); // Top vertex
    path.lineTo(tileSize * 2, tileSize / 2); // Right vertex
    path.lineTo(tileSize, tileSize); // Bottom vertex
    path.lineTo(0, tileSize / 2); // Left vertex
    path.close();

    // Draw the base tile color (default transparent if no tileColor)
    if (tileColor != null && tileColor != Colors.transparent) {
      paint.color = tileColor!;
      canvas.drawPath(path, paint);
    } else {
      paint.color = Colors.grey.withOpacity(0.1); // Optional: faint base color
      canvas.drawPath(path, paint);
    }

    // Draw highlight if applicable, overriding tileColor during drag
    if (isHighlighted) {
      paint.color = Colors.yellow.withOpacity(0.3);
      canvas.drawPath(path, paint);
    }

    // Draw the image if present
    if (imagePath != null && imageCache.containsKey(imagePath)) {
      final image = imageCache[imagePath]!;
      final imageWidth = image.width.toDouble();
      final imageHeight = image.height.toDouble();

      final baseScale = min(tileSize / imageWidth, tileSize / imageHeight);
      final scale = baseScale * imageScaleFactor;
      final scaledWidth = imageWidth * scale;
      final scaledHeight = imageHeight * scale;

      final centerX = tileSize;
      final centerY = tileSize / 3;

      final offsetX = centerX - (scaledWidth / 2);
      final offsetY = centerY - (scaledHeight / 2);

      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, imageWidth, imageHeight),
        Rect.fromLTWH(offsetX, offsetY, scaledWidth, scaledHeight),
        Paint(),
      );
    }
  }

  @override
  bool shouldRepaint(covariant IsometricTilePainter oldDelegate) {
    return oldDelegate.isHighlighted != isHighlighted ||
        oldDelegate.tileColor != tileColor ||
        oldDelegate.imagePath != imagePath;
  }
}

class IsometricGridPainter extends CustomPainter {
  final int rows;
  final int cols;
  final double tileSize;

  IsometricGridPainter({
    required this.rows,
    required this.cols,
    required this.tileSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = ColorSys.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        // Skip the tile at (0, 0)
        if (row == 0 && col == 0) continue;

        double isoX = cols * tileSize + (col - row) * tileSize;
        double isoY = (col + row) * (tileSize / 2);
        _drawTile(canvas, isoX, isoY, tileSize, paint);
      }
    }
  }

  void _drawTile(Canvas canvas, double x, double y, double size, Paint paint) {
    Path path = Path();
    path.moveTo(x, y);
    path.lineTo(x + size, y + size / 2);
    path.lineTo(x, y + size);
    path.lineTo(x - size, y + size / 2);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
