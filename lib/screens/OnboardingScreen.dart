// ignore_for_file: file_names

import 'package:epi/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../utils/ColorsSys.dart';
import '../utils/Constants.dart';
import '../utils/Strings.dart';
import '../utils/sessionManager.dart';
import '../widgets/myCustomButton.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late SessionManager sessionManager;
  late PageController _pageController;

  int currentIndex = 0;
  final List<String> titles = [
    Strings.stepOneTitle,
    Strings.stepTwoTitle,
    Strings.stepThreeTitle
  ];

  final List<String> subtitles = [
    Strings.stepOneContent,
    Strings.stepTwoContent,
    Strings.stepThreeContent
  ];

  @override
  void initState() {
    super.initState();
    sessionManager = SessionManager();
    if (sessionManager.getValue(INTROPAGECHECK) != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.toNamed('/LoginPage', arguments: 'Login Page');
      });
    }
    _pageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: <Widget>[
            PageView(
              onPageChanged: (int page) {
                setState(() {
                  currentIndex = page;
                });
              },
              controller: _pageController,
              children: <Widget>[
                makePage(
                    image: 'assets/images/step-one.png',
                    title: titles[0],
                    content: subtitles[0],
                    imageBottom: MediaQuery.of(context).size.height * 0.32),
                makePage(
                    image: 'assets/images/step-two.png',
                    title: titles[1],
                    content: subtitles[1],
                    imageBottom: MediaQuery.of(context).size.height * 0.32),
                makePage(
                    image: 'assets/images/step-three.png',
                    title: titles[2],
                    content: subtitles[2],
                    imageBottom: MediaQuery.of(context).size.height * 0.30),
              ],
            ),

            /// Bottom White Container
            Container(
              height: screenHeight * 0.37,
              padding: EdgeInsets.only(
                  left: screenWidth * 0.02,
                  right: screenWidth * 0.02,
                  top: screenHeight * 0.025,
                  bottom: screenHeight * 0.03),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                    top: Radius.circular(screenWidth * 0.1)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  AnimationLimiter(
                    child: Column(
                      children: AnimationConfiguration.toStaggeredList(
                        duration: const Duration(milliseconds: 375),
                        childAnimationBuilder: (widget) => SlideAnimation(
                          verticalOffset: 50.0,
                          child: FadeInAnimation(
                            child: widget,
                          ),
                        ),
                        children: [
                          /// Dots Indicator
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                                screenWidth * 0.08, 0, 0, 0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: List.generate(3,
                                  (index) => _indicator(index == currentIndex)),
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.02),

                          /// Title
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                                screenWidth * 0.05, 0, 0, 0),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                titles[currentIndex],
                                textAlign: TextAlign.left,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                        color: ColorSys.colorBlue1000,
                                        fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.01),

                          /// Subtitle
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                                screenWidth * 0.05, 0, screenWidth * 0.05, 0),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                subtitles[currentIndex],
                                textAlign: TextAlign.left,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: ColorSys.colorBlue1000,
                                    ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
                    child: AnimationLimiter(
                      child: Column(
                        children: AnimationConfiguration.toStaggeredList(
                          duration: const Duration(milliseconds: 375),
                          childAnimationBuilder: (widget) => SlideAnimation(
                            verticalOffset: 50.0,
                            child: FadeInAnimation(
                              child: widget,
                            ),
                          ),
                          children: [
                            MyCustomButton(
                              title: "Create an Account",
                              onPressed: () {
                                Get.toNamed(AppRoutes.MITHUCHARACTER);
                              },
                            ),
                            SizedBox(height: screenHeight * 0.012),
                            MyCustomButton(
                              title: "Log in",
                              isOutlined: true,
                              onPressed: () {
                                Get.toNamed(AppRoutes.LOGIN);
                              },
                            ),
                          ],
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
    );
  }

  Widget makePage({
    required String image,
    required String title,
    required String content,
    required double? imageBottom,
    bool reverse = false,
  }) {
    return Stack(
      children: [
        /// Adjusted Image Position
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          bottom: imageBottom,
          child: Image.asset(
            image,
            fit: BoxFit.fill,
          ),
        ),
      ],
    );
  }

  // Animation for dots
  Widget _indicator(bool isActive) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: isActive ? 8 : 8, // Slightly larger dot when active
      width: isActive ? 8 : 8, // Keep it circular
      margin: const EdgeInsets.only(right: 5),
      decoration: BoxDecoration(
        color: isActive
            ? ColorSys.colorBlue1000
            : ColorSys.gray, // Highlight active dot
        borderRadius: BorderRadius.circular(100), // Ensure it's always a circle
      ),
    );
  }
}
