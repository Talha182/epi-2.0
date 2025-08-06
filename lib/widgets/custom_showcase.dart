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
    final appTheme = Theme.of(context).textTheme;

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
          return "assets/images/character_1.png";
      }
    }

    return Showcase.withWidget(
      targetBorderRadius: isRound
          ? BorderRadius.circular(200)
          : BorderRadius.all(Radius.circular(borderRadius!)),
      targetPadding: overlayPadding,
      key: showcaseKey,
      height: 150, // Fixed height for the showcase container
      width: MediaQuery.of(context).size.width * 0.8, // 80% of screen width
      container: Container(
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
                mainAxisSize: MainAxisSize.min,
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
                            }
                            if (isFinished == true) {
                              ShowCaseWidget.of(context).dismiss();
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
      overlayColor: Colors.black,
      overlayOpacity: 0.85,
      targetShapeBorder: isRound
          ? const CircleBorder()
          : RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius!),
      ),
      child: child,
    );
  }
}