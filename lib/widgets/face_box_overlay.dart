import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import '../age_gender_api.dart';

class FaceBoxOverlay extends StatelessWidget {
  final File imageFile;
  final FaceBox faceBox;
  final double containerHeight;

  const FaceBoxOverlay({
    super.key,
    required this.imageFile,
    required this.faceBox,
    this.containerHeight = 280,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<img.Image?>(
      future: _decodeImage(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Container(
            height: containerHeight,
            color: const Color(0xFFFEFCF7),
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        final decoded = snapshot.data!;
        final originalWidth = decoded.width.toDouble();
        final originalHeight = decoded.height.toDouble();

        return LayoutBuilder(
          builder: (context, constraints) {
            final displayWidth = constraints.maxWidth;
            final displayHeight = containerHeight;

            return Stack(
              fit: StackFit.expand,
              children: [
                Image.file(
                  imageFile,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  height: double.infinity,
                ),
                CustomPaint(
                  painter: _FaceBoxPainter(
                    originalImageWidth: originalWidth,
                    originalImageHeight: originalHeight,
                    displayWidth: displayWidth,
                    displayHeight: displayHeight,
                    faceBox: faceBox,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<img.Image?> _decodeImage() async {
    try {
      final bytes = await imageFile.readAsBytes();
      return img.decodeImage(bytes);
    } catch (e) {
      return null;
    }
  }
}

class _FaceBoxPainter extends CustomPainter {
  final double originalImageWidth;
  final double originalImageHeight;
  final double displayWidth;
  final double displayHeight;
  final FaceBox faceBox;

  _FaceBoxPainter({
    required this.originalImageWidth,
    required this.originalImageHeight,
    required this.displayWidth,
    required this.displayHeight,
    required this.faceBox,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Calculate the actual image display rectangle (accounting for BoxFit.contain)
    final imageAspectRatio = originalImageWidth / originalImageHeight;
    final containerAspectRatio = displayWidth / displayHeight;

    double imageDisplayWidth;
    double imageDisplayHeight;
    double offsetX = 0;
    double offsetY = 0;

    if (imageAspectRatio > containerAspectRatio) {
      // Image is wider relative to container - fit to width
      imageDisplayWidth = displayWidth;
      imageDisplayHeight = displayWidth / imageAspectRatio;
      offsetY = (displayHeight - imageDisplayHeight) / 2;
    } else {
      // Image is taller relative to container - fit to height
      imageDisplayHeight = displayHeight;
      imageDisplayWidth = displayHeight * imageAspectRatio;
      offsetX = (displayWidth - imageDisplayWidth) / 2;
    }

    // Scale factors from original image to displayed image
    final scaleX = imageDisplayWidth / originalImageWidth;
    final scaleY = imageDisplayHeight / originalImageHeight;

    // Map face box coordinates to display coordinates
    final boxLeft = offsetX + faceBox.x * scaleX;
    final boxTop = offsetY + faceBox.y * scaleY;
    final boxWidth = faceBox.width * scaleX;
    final boxHeight = faceBox.height * scaleY;

    // Draw semi-transparent fill
    final fillPaint = Paint()
      ..color = const Color(0xFF8FA880).withAlpha(30)
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromLTWH(boxLeft, boxTop, boxWidth, boxHeight),
      fillPaint,
    );

    // Draw bounding box
    final borderPaint = Paint()
      ..color = const Color(0xFF8FA880)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    canvas.drawRect(
      Rect.fromLTWH(boxLeft, boxTop, boxWidth, boxHeight),
      borderPaint,
    );

    // Draw corner accents
    final cornerLength = 20.0;
    final cornerPaint = Paint()
      ..color = const Color(0xFF8FA880)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    // Top-left corner
    canvas.drawLine(
      Offset(boxLeft, boxTop + cornerLength),
      Offset(boxLeft, boxTop),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(boxLeft, boxTop),
      Offset(boxLeft + cornerLength, boxTop),
      cornerPaint,
    );

    // Top-right corner
    canvas.drawLine(
      Offset(boxLeft + boxWidth - cornerLength, boxTop),
      Offset(boxLeft + boxWidth, boxTop),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(boxLeft + boxWidth, boxTop),
      Offset(boxLeft + boxWidth, boxTop + cornerLength),
      cornerPaint,
    );

    // Bottom-left corner
    canvas.drawLine(
      Offset(boxLeft, boxTop + boxHeight - cornerLength),
      Offset(boxLeft, boxTop + boxHeight),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(boxLeft, boxTop + boxHeight),
      Offset(boxLeft + cornerLength, boxTop + boxHeight),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(boxLeft + boxWidth - cornerLength, boxTop + boxHeight),
      Offset(boxLeft + boxWidth, boxTop + boxHeight),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(boxLeft + boxWidth, boxTop + boxHeight),
      Offset(boxLeft + boxWidth, boxTop + boxHeight - cornerLength),
      cornerPaint,
    );

    // Draw label
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'Face',
        style: TextStyle(
          color: const Color(0xFF8FA880),
          fontSize: 12,
          fontWeight: FontWeight.w600,
          shadows: [
            Shadow(
              color: Colors.white.withAlpha(200),
              blurRadius: 2,
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(boxLeft + 4, boxTop - textPainter.height - 4),
    );
  }

  @override
  bool shouldRepaint(covariant _FaceBoxPainter oldDelegate) {
    return oldDelegate.faceBox != faceBox ||
        oldDelegate.displayWidth != displayWidth ||
        oldDelegate.displayHeight != displayHeight;
  }
}
