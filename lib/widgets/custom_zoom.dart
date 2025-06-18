import 'package:flutter/material.dart';

class ZoomableImage extends StatelessWidget {
  final String imagePath;

  const ZoomableImage({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      panEnabled: true,
      scaleEnabled: true,
      constrained: true,
      minScale: 1.0,
      maxScale: 4.0,
      clipBehavior: Clip.hardEdge,
      child: Image.asset(
        imagePath,
        fit: BoxFit.contain,
        width: double.infinity,
        errorBuilder: (_, __, ___) => const Icon(
          Icons.broken_image,
          size: 100,
          color: Colors.grey,
        ),
      ),
    );
  }
}
