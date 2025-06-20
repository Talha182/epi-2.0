import 'package:epi/screens/privacy_policy/privacy_policy.dart';
import 'package:epi/screens/privacy_policy/terms_condition.dart';
import 'package:epi/widgets/customAppBar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showcaseview/showcaseview.dart';
import '../../../widgets/custom_showcase.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart'; // Import the package

class HelpScreen extends StatelessWidget {
  HelpScreen({super.key});

  // GlobalKeys for showcase
  final GlobalKey _contactUsKey = GlobalKey();
  final GlobalKey _termsKey = GlobalKey();
  final GlobalKey _privacyKey = GlobalKey();
  final GlobalKey _appInfoKey = GlobalKey();

  void startShowcase(BuildContext context) {
    ShowCaseWidget.of(context).startShowCase([
      _contactUsKey,
      _termsKey,
      _privacyKey,
      _appInfoKey,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: CustomAppBar(
        showBackButton: true,
        title: "Help",
        showProfileImage: true, // Ensure profile image is shown
        onProfilePressed: () {
          startShowcase(context);
        },
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
        child: AnimationLimiter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: AnimationConfiguration.toStaggeredList(
              duration: const Duration(milliseconds: 375),
              childAnimationBuilder: (widget) => SlideAnimation(
                verticalOffset: 50.0,
                child: FadeInAnimation(
                  child: widget,
                ),
              ),
              children: [
                SizedBox(height: screenHeight * 0.02),

                // Help Items wrapped in CustomShowcase
                // CustomShowcase(
                //   imageIndex: 1,
                //   showcaseKey: _contactUsKey,
                //   description: "Get in touch with our support team asdasd asdasd asd asd asdasdasdasd as dadasda asd",
                //   child: HelpItem(
                //     title: "Contact Us",
                //     onTap: () {
                //     },
                //   ),
                // ),
                CustomShowcase(
                  imageIndex: 1,
                  showcaseKey: _termsKey,
                  description: "Read our terms and conditions.",
                  child: HelpItem(
                    title: "Terms and Conditions",
                    onTap: () {
                      Get.to(() => TermsConditionScreen());
                    },
                  ),
                ),
                CustomShowcase(
                  imageIndex: 1,
                  showcaseKey: _privacyKey,
                  description: "Learn about our privacy policies.",
                  child: HelpItem(
                    title: "Privacy Policy",
                    onTap: () {
                      Get.to(() => PrivacyPolicyScreen());
                    },
                  ),
                ),
                // CustomShowcase(
                //   imageIndex: 1,
                //   showcaseKey: _appInfoKey,
                //   description: "View information about the app.",
                //   child: HelpItem(
                //     title: "App Info",
                //     showDivider: false,
                //     onTap: () {
                //     },
                //   ),
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Custom Widget for Help Items (Now Fully Responsive)
class HelpItem extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  final bool? showDivider;

  const HelpItem({
    super.key,
    required this.title,
    required this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    final appTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: screenHeight * 0.012),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
              child: Text(
                title,
                style:
                appTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
        if (showDivider!)
          Divider(
            thickness: screenHeight * 0.0015,
            color: Colors.grey.shade300,
          ),
      ],
    );
  }
}