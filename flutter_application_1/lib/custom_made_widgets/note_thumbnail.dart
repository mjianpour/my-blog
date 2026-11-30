import 'package:flutter/material.dart';
import 'package:flutter_application_1/src/size_manager.dart';

class NoteThumbnail extends StatefulWidget {
  const NoteThumbnail({super.key, this.documentWidth = 200.0});

  final double documentWidth;

  @override
  State<NoteThumbnail> createState() => _NoteThumbnailState();
}

class _NoteThumbnailState extends State<NoteThumbnail> {
  @override
  Widget build(BuildContext context) {
    final w = widget.documentWidth;
    return Stack(
      alignment: Alignment.topRight,
      children: [
        SizedBox(
          width: w,
          height: w * 2,
          child: CustomPaint(
            size: Size(w, 1.35 * w),
            painter: const BottomSheet(),
          ),
        ),
        SizedBox(
          width: w * 0.3,
          height: w * 0.3,
          child: CustomPaint(
            size: Size(w * 0.3, w * 0.3),
            painter: const FoldedSheet(),
          ),
        ),
      ],
    );
  }
}

class BottomSheet extends CustomPainter {
  const BottomSheet({this.r = SizeManager.large});

  final double r;
  static const double bottomFactor = 1.0; // was 1.4; 1.0 keeps it on-canvas

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color.fromARGB(255, 232, 232, 232)
      ..style = PaintingStyle.fill;

    final bottom = size.height * bottomFactor;

    final path = Path()
      ..moveTo(r, 0)
      ..lineTo(size.width * 7 / 10, 0)
      ..lineTo(size.width, size.width * 3 / 10)
      ..lineTo(size.width, bottom - r)
      ..quadraticBezierTo(
        size.width, // control x: at the corner
        bottom, // control y: at the corner
        size.width - r,
        bottom,
      )
      ..lineTo(r, bottom)
      ..quadraticBezierTo(0, bottom, 0, bottom - r)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..close();

    // Opaque fill → transparentOccluder = false gives a tighter material shadow.
    canvas.drawShadow(path, Colors.black.withOpacity(0.4), 6.0, false);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant BottomSheet oldDelegate) => oldDelegate.r != r;
}

class FoldedSheet extends CustomPainter {
  const FoldedSheet({this.r = SizeManager.large * 1.3});

  final double r;
  static const double bottomFactor = 1.0; // was 1.4; 1.0 keeps it on-canvas

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color.fromARGB(255, 250, 250, 250)
      ..style = PaintingStyle.fill;

    final bottom = size.height * bottomFactor;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(r, bottom)
      ..quadraticBezierTo(
        0, // control x: at the corner
        bottom, // control y: at the corner
        0,
        bottom - r,
      )
      ..close();

    canvas.drawShadow(path, Colors.black.withOpacity(0.4), 6.0, false);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant FoldedSheet oldDelegate) => oldDelegate.r != r;
}
