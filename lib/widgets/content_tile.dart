// ignore_for_file: deprecated_member_use

import 'package:epi/utils/ColorsSys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../screens/contents/content_controller.dart';

class ContentTile extends StatelessWidget {
  final String title;
  final String icon;
  final int contentId;
  final VoidCallback onTap;
  final bool? showProgress;


  const ContentTile({
    super.key,
    required this.title,
    required this.icon,
    required this.contentId,
    this.showProgress = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final appTheme = Theme.of(context).textTheme;
    final ContentController contentController = Get.find<ContentController>();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: ColorSys.primaryLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: appTheme.bodyMedium?.copyWith(
                      color: ColorSys.blackText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: ColorSys.secondaryLight,
                    shape: BoxShape.circle,
                  ),
                  child: SvgPicture.asset(
                    icon,
                    color: ColorSys.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if(showProgress!)
            Obx(() {
                double progress =
                    contentController.getContentProgress(contentId);
              return LinearProgressIndicator(
                value: progress / 100,
                backgroundColor: Colors.white,
                valueColor: AlwaysStoppedAnimation<Color>(ColorSys.primary),
                minHeight: 8,
                borderRadius: BorderRadius.circular(10),
              );
            }),
          ],
        ),
      ),
    );
  }
}
