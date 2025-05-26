import 'package:epi/utils/ColorsSys.dart';
import 'package:flutter/material.dart';
import 'package:showcaseview/showcaseview.dart';

class CustomShowcase extends StatelessWidget {
  final GlobalKey showcaseKey;
  final String description;
  final Widget child;
  final double? borderRadius;
  final bool isRound;
  final VoidCallback? onNext;
  final bool? isFinished;
  final EdgeInsets overlayPadding;
  final bool showAbove;
  final int imageIndex;

  const CustomShowcase({
    super.key,
    required this.showcaseKey,
    required this.description,
    required this.child,
    this.borderRadius = 15,
    this.isRound = false,
    this.onNext,
    this.isFinished = false,
    required this.imageIndex,
    this.overlayPadding = EdgeInsets.zero,
    this.showAbove = false,
  });

  @override
  Widget build(BuildContext context) {
    const textStyle = TextStyle(fontSize: 16, color: Colors.white);
    final maxTextWidth = MediaQuery.of(context).size.width * 0.7;
    final textSpan = TextSpan(text: description, style: textStyle);
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
      maxLines: null,
    );
    textPainter.layout(maxWidth: maxTextWidth);
    final appTheme = Theme.of(context).textTheme;
    final textHeight = textPainter.size.height;
    const buttonHeight = 48.0;
    const padding = 100.0;

    final containerHeight = textHeight + buttonHeight + padding;
    final containerWidth = textPainter.size.width + padding;
    final RenderBox? renderBox =
        showcaseKey.currentContext?.findRenderObject() as RenderBox?;
    final Offset targetPosition =
        renderBox?.localToGlobal(Offset.zero) ?? Offset.zero;

    final offsetY = showAbove ? targetPosition.dy - containerHeight - 30 : 0.0;
    // Determine which image to show
    String getImagePath() {
      switch (imageIndex) {
        case 1:
          return "assets/images/show1.png";
        case 2:
          return "assets/images/show2.png";
        case 3:
          return "assets/images/show3.png";
        case 4:
          return "assets/images/show4.png";
        case 5:
          return "assets/images/show5.png";
        case 6:
          return "assets/images/show6.png";
        case 7:
          return "assets/images/show7.png";
        case 8:
          return "assets/images/show8.png";
        default:
          return "assets/images/character_1.png"; // Default image
      }
    }

    return Showcase.withWidget(
      targetBorderRadius: isRound
          ? BorderRadius.circular(200)
          : BorderRadius.all(Radius.circular(borderRadius!)),
      targetPadding: overlayPadding,
      key: showcaseKey,
      container: Transform.translate(
        offset: Offset(0, offsetY),
        child: Container(
          padding: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: ColorSys.colorBlue1000, width: 2),
            borderRadius: BorderRadius.circular(10.0),
          ),
          child: Row(
            children: [
              Flexible(
                flex: 1,
                child: Image.asset(
                  width: 80,
                  height: 80,

                  getImagePath(),
                ),
              ),
              Flexible(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      description,
                      style: appTheme.labelSmall
                          ?.copyWith(color: ColorSys.textGrey),
                      textAlign: TextAlign.left,
                      softWrap: true,
                      overflow: TextOverflow.visible,
                    ),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onTap: () {
                              ShowCaseWidget.of(context).dismiss();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 5, horizontal: 25),
                              decoration: BoxDecoration(
                                border: Border.all(color: ColorSys.primary),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                "Skip",
                                style: appTheme.labelSmall
                                    ?.copyWith(color: ColorSys.primary),
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          GestureDetector(
                            onTap: () {
                              if (onNext != null) {
                                onNext!();
                                ShowCaseWidget.of(context).next();
                              } else {
                                ShowCaseWidget.of(context).next();
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 6, horizontal: 25),
                              decoration: BoxDecoration(
                                color: ColorSys.colorBlue1000,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                isFinished! ? "Finish" : "Next",
                                style: appTheme.labelSmall
                                    ?.copyWith(color: Colors.white),
                              ),
                            ),
                          )
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      overlayColor: Colors.black45,
      overlayOpacity: 0.75,
      targetShapeBorder: isRound
          ? CircleBorder() // Ensure perfect circular shape
          : RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius!),
            ),
      height: containerHeight,
      width: containerWidth,
      child: child,
    );
  }
}
