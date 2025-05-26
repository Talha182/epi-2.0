// ignore_for_file: library_private_types_in_public_api, file_names

import 'package:epi/widgets/myCustomButton.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:get/get.dart';
import '../modules/module_controller.dart';

class IntroVideoScreen extends StatefulWidget {
  final int moduleId;
  final String videoUrl;

  const IntroVideoScreen(
      {super.key, required this.moduleId, required this.videoUrl});

  @override
  _IntroVideoScreenState createState() => _IntroVideoScreenState();
}

class _IntroVideoScreenState extends State<IntroVideoScreen> {
  late VideoPlayerController _controller;
  bool _isVideoFinished = false;
  final ModuleController moduleController = Get.find();

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(widget.videoUrl)
      ..initialize().then((_) {
        setState(() {});
        _controller.play();
      });

    _controller.addListener(() {
      if (_controller.value.position >= _controller.value.duration && !_isVideoFinished) {
        setState(() {
          _isVideoFinished = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onVideoComplete() {
    moduleController.markIntroAsWatched(widget.moduleId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Center(
            child: _controller.value.isInitialized
                ? AspectRatio(
              aspectRatio: _controller.value.aspectRatio,
              child: VideoPlayer(_controller),
            )
                : const CircularProgressIndicator(),
          ),
          if (_isVideoFinished)
            Positioned(
              bottom: 50,
              left: 20,
              right: 20,
              child: MyCustomButton(title: "Continue", onPressed: _onVideoComplete)
            ),
        ],
      ),
    );
  }
}
