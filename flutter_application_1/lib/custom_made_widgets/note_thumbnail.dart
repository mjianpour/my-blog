import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_application_1/src/size_manager.dart';
import 'package:flutter_application_1/viewers/pdf_first_page_viewer.dart';

Future<ui.Image?> _decodeImage(Uint8List? bytes) async {
  if (bytes == null || bytes.isEmpty) return null;
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  return frame.image;
}

/// A PDF-first-page thumbnail that fills whatever box its parent gives it.
///
/// No fixed size is imposed. Wrap it in a [SizedBox], [AspectRatio],
/// [Expanded], or let it fill a [GridView] tile — the sheet shape scales to
/// the available space, the rendered PDF page cover-fits into it, and the
/// corner fold sits exactly on the sheet's top-right cut.
class NoteThumbnail extends StatefulWidget {
  const NoteThumbnail({
    super.key,
    this.documentPath = "assets/pdfs/sample.pdf",
    required double documentWidth,
  });

  final String documentPath;

  @override
  State<NoteThumbnail> createState() => _NoteThumbnailState();
}

class _NoteThumbnailState extends State<NoteThumbnail> {
  ui.Image? _pageImage;

  @override
  void initState() {
    super.initState();
    _loadPage();
  }

  @override
  void didUpdateWidget(covariant NoteThumbnail old) {
    super.didUpdateWidget(old);
    if (old.documentPath != widget.documentPath) {
      _loadPage();
    }
  }

  Future<void> _loadPage() async {
    final bytes = await getFirstPageAsImage(widget.documentPath);
    if (!mounted) return;

    final decoded = await _decodeImage(bytes);
    if (!mounted) {
      decoded?.dispose();
      return;
    }

    setState(() {
      _pageImage?.dispose();
      _pageImage = decoded;
    });
  }

  @override
  void dispose() {
    _pageImage?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        // If the parent gives unbounded constraints, we can't derive the
        // corner cut. Fall back gracefully instead of painting infinity.
        if (!w.isFinite || !h.isFinite) {
          return const ColoredBox(color: Color(0xFFE8E8E8));
        }

        final foldSide = w * BottomSheet.cornerFraction;

        return SizedBox(
          width: w,
          height: h,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // The sheet fills the whole box. Its top-right corner cut is
              // (w - foldSide, 0) -> (w, foldSide).
              Positioned.fill(
                child: CustomPaint(painter: BottomSheet(image: _pageImage)),
              ),
              // The fold occupies EXACTLY the square of that corner cut,
              // anchored at the sheet's top-right corner.
              Positioned(
                top: 0,
                right: 0,
                width: foldSide,
                height: foldSide,
                child: const CustomPaint(painter: FoldedSheet()),
              ),
            ],
          ),
        );
      },
    );
  }
}

class BottomSheet extends CustomPainter {
  const BottomSheet({this.r = SizeManager.large, this.image});

  final double r;
  final ui.Image? image;

  static const double bottomFactor = 1.0;

  /// Fraction of width used for the top-right corner cut.
  /// Diagonal runs from (1 - cornerFraction, 0) to (1, cornerFraction).
  static const double cornerFraction = 0.3;

  @override
  void paint(Canvas canvas, Size size) {
    final fallbackPaint = Paint()
      ..color = const Color.fromARGB(255, 232, 232, 232)
      ..style = PaintingStyle.fill;

    final bottom = size.height * bottomFactor;
    final cut = size.width * cornerFraction;

    final path = Path()
      ..moveTo(r, 0)
      ..lineTo(size.width - cut, 0) // top edge stops at the cut
      ..lineTo(size.width, cut) // diagonal down to the right edge
      ..lineTo(size.width, bottom - r)
      ..quadraticBezierTo(size.width, bottom, size.width - r, bottom)
      ..lineTo(r, bottom)
      ..quadraticBezierTo(0, bottom, 0, bottom - r)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..close();

    // Drop shadow, using the un-clipped outline.
    canvas.drawShadow(path, Colors.black.withOpacity(0.4), 6.0, false);

    // Grey backing so the sheet reads as paper when the image isn't ready.
    canvas.drawPath(path, fallbackPaint);

    if (image != null) {
      canvas.save();
      canvas.clipPath(path);

      final src = Rect.fromLTWH(
        0,
        0,
        image!.width.toDouble(),
        image!.height.toDouble(),
      );
      final dst = _coverRect(
        Size(image!.width.toDouble(), image!.height.toDouble()),
        size,
      );
      canvas.drawImageRect(image!, src, dst, Paint());

      canvas.restore();
    }
  }

  /// Rect that "covers" [target] while preserving [source]'s aspect ratio,
  /// centered. The image is cropped to fill the whole box.
  Rect _coverRect(Size source, Size target) {
    final scale = (target.width / source.width).clamp(
      target.height / source.height,
      double.infinity,
    );
    final w = source.width * scale;
    final h = source.height * scale;
    return Rect.fromLTWH((target.width - w) / 2, (target.height - h) / 2, w, h);
  }

  @override
  bool shouldRepaint(covariant BottomSheet old) =>
      old.r != r || old.image != image;
}

class FoldedSheet extends CustomPainter {
  const FoldedSheet({this.r});

  /// Corner radius. If null, derived from size so the rounded corner keeps
  /// its proportions at any scale.
  final double? r;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color.fromARGB(255, 250, 250, 250)
      ..style = PaintingStyle.fill;

    final radius = r ?? size.shortestSide * 0.18;

    // Bottom-left triangle only. Hypotenuse (0,0)->(w,h) lies exactly on the
    // sheet's diagonal cut. Right angle at bottom-left (0,h), rounded.
    //
    //   (0,0)
    //      \  ← hypotenuse (overlays sheet's cut)
    //       \
    //        \
    //   (0,h-r) ─── (0,h) ───── (w,h)
    //        ╰ rounded corner
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(radius, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - radius)
      ..close(); // straight vertical edge back up to (0,0)

    canvas.drawShadow(path, Colors.black.withOpacity(0.4), 6.0, false);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant FoldedSheet oldDelegate) => oldDelegate.r != r;
}
