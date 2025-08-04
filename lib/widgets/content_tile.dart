
// ✅ Unified ContentTile that handles both content and tests
// ignore_for_file: deprecated_member_use

import 'package:epi/utils/ColorsSys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../screens/contents/content_controller.dart';
class ContentTile extends StatelessWidget {
  final String title;
  final String icon;
  final int itemId; // ✅ Generic ID (contentId or testId)
  final String itemType; // ✅ 'content' or 'test'
  final VoidCallback onTap;
  final bool? showProgress;

  const ContentTile({
    super.key,
    required this.title,
    required this.icon,
    required this.itemId,
    required this.itemType,
    this.showProgress = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final appTheme = Theme.of(context).textTheme;
    final ContentController contentController = Get.find<ContentController>();

    // ✅ Determine if this is a test or content
    final bool isTest = itemType == 'test';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          // ✅ Same background color for both content and tests
          color: ColorSys.primaryLight,
          borderRadius: BorderRadius.circular(12),
          // ✅ Same border color when completed

        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      // ✅ Show completion check mark with same color
                      Obx(() {
                        bool isCompleted = isTest
                            ? contentController.isTestCompleted(itemId)
                            : contentController.isContentCompleted(itemId);
                        return isCompleted
                            ? Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: ColorSys.primary, // ✅ Same color for both
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 16,
                          ),
                        )
                            : const SizedBox.shrink();
                      }),
                      Expanded(
                        child: Text(
                          title,
                          style: appTheme.bodyMedium?.copyWith(
                            color: ColorSys.blackText, // ✅ Same text color for both
                            fontWeight: FontWeight.w500, // ✅ Same font weight for both
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: ColorSys.secondaryLight, // ✅ Same container color for both
                    shape: BoxShape.circle,
                  ),
                  child: isTest
                      ? Icon(
                    Icons.quiz,
                    color: ColorSys.primary, // ✅ Same icon color
                    size: 20,
                  )
                      : SvgPicture.asset(
                    icon,
                    color: ColorSys.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (showProgress!)
              Obx(() {
                double progress = isTest
                    ? contentController.getTestProgress(itemId)
                    : contentController.getContentProgress(itemId);
                bool isCompleted = isTest
                    ? contentController.isTestCompleted(itemId)
                    : contentController.isContentCompleted(itemId);

                return Column(
                  children: [
                    LinearProgressIndicator(
                      value: progress / 100,
                      backgroundColor: Colors.white,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        ColorSys.primary, // ✅ Same progress bar color for both
                      ),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    const SizedBox(height: 4),

                  ],
                );
              }),
          ],
        ),
      ),
    );
  }
}