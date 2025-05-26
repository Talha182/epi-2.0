// ignore_for_file: library_private_types_in_public_api, deprecated_member_use, avoid_print, file_names

import 'package:chewie/chewie.dart';
import 'package:epi/controllers/welcomeVideoController.dart';
import 'package:epi/utils/ColorsSys.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WelcomScreen extends StatelessWidget {

  WelcomScreen({super.key});

  final WelcomeVideoController videoController = Get.put(WelcomeVideoController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned.fill(
            child: Obx(() {
              return videoController.isLoading.value
                  ? const Center(child: CircularProgressIndicator())
                  : FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: videoController.videoPlayerController!.value.size.width,
                  height: videoController.videoPlayerController!.value.size.height,
                  child: Chewie(controller: videoController.chewieController!),
                ),
              );
            }),
          ),
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Obx(() {
              return ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: videoController.isVideoCompleted.value
                      ? ColorSys.colorBlue1000
                      : ColorSys.gray,
                  disabledBackgroundColor: ColorSys.gray,
                  padding: EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: videoController.isVideoCompleted.value
                    ? () => Get.offNamed('/LoginPage')
                    : null,
                child: const Text(
                  "Next",
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

}