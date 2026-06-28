import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../models/hazard_detection_result.dart';
import '../theme/app_theme.dart';

/// Displays an image file with an optional bounding box drawn on top.
///
/// The box's (x, y, width, height) are normalized 0-1 fractions of the
/// *original* image dimensions. To keep the box perfectly aligned no
/// matter how the image is scaled on screen, this widget first reads the
/// image's natural size, builds a same-aspect-ratio canvas sized exactly
/// to it, draws the box in that canvas's local coordinate space, and then
/// lets [FittedBox] scale the whole thing uniformly to fit [height].
class HazardImageWithBoundingBox extends StatefulWidget {
  final File imageFile;
  final BoundingBox? boundingBox;
  final HazardSeverity severity;
  final double height;

  const HazardImageWithBoundingBox({
    super.key,
    required this.imageFile,
    required this.severity,
    this.boundingBox,
    this.height = 280,
  });

  @override
  State<HazardImageWithBoundingBox> createState() =>
      _HazardImageWithBoundingBoxState();
}

class _HazardImageWithBoundingBoxState
    extends State<HazardImageWithBoundingBox> {
  ui.Image? _decodedImage;

  @override
  void initState() {
    super.initState();
    _decodeImage();
  }

  Future<void> _decodeImage() async {
    final Uint8List bytes = await widget.imageFile.readAsBytes();
    final ui.Image decoded = await decodeImageFromList(bytes);
    if (mounted) setState(() => _decodedImage = decoded);
  }

  @override
  Widget build(BuildContext context) {
    final boxColor = styleForSeverity(widget.severity).color;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: widget.height,
        width: double.infinity,
        color: AppColors.surface,
        alignment: Alignment.center,
        child: _decodedImage == null
            ? const Center(child: CircularProgressIndicator())
            : FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: _decodedImage!.width.toDouble(),
                  height: _decodedImage!.height.toDouble(),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(widget.imageFile, fit: BoxFit.fill),
                      if (widget.boundingBox != null)
                        CustomPaint(
                          painter: _BoundingBoxPainter(
                            box: widget.boundingBox!,
                            color: boxColor,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

/// Paints a bounding box using fractional (0-1) coordinates relative to
/// the canvas size, which is set to exactly match the image's natural
/// pixel dimensions by the parent widget above.
class _BoundingBoxPainter extends CustomPainter {
  final BoundingBox box;
  final Color color;

  _BoundingBoxPainter({required this.box, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      box.x.clamp(0.0, 1.0) * size.width,
      box.y.clamp(0.0, 1.0) * size.height,
      box.width.clamp(0.0, 1.0) * size.width,
      box.height.clamp(0.0, 1.0) * size.height,
    );

    // Stroke width is scaled relative to image size so the box reads
    // consistently whether the source photo is small or huge.
    final strokeWidth = (size.shortestSide * 0.006).clamp(2.0, 6.0);

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final fillPaint = Paint()
      ..color = color.withOpacity(0.12)
      ..style = PaintingStyle.fill;

    final radius = Radius.circular(size.shortestSide * 0.01);
    final rrect = RRect.fromRectAndRadius(rect, radius);
    canvas.drawRRect(rrect, fillPaint);
    canvas.drawRRect(rrect, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _BoundingBoxPainter oldDelegate) {
    return oldDelegate.box != box || oldDelegate.color != color;
  }
}
