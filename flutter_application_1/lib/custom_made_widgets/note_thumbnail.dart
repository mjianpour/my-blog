import 'dart:collection';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_application_1/src/size_manager.dart';
import 'package:flutter_application_1/viewers/pdf_first_page_viewer.dart';

// ─── Ref-counted, path-keyed thumbnail cache ─────────────────────────
class _ThumbnailCache {
  _ThumbnailCache._();
  static final _ThumbnailCache instance = _ThumbnailCache._();

  static const int _maxEntries = 30;

  final LinkedHashMap<String, _CacheEntry> _map = LinkedHashMap();
  final Map<String, Future<ui.Image?>> _inflight = {};

  /// Returns the image for [path] if already cached (and bumps recency),
  /// otherwise null. Caller must call [release] when done.
  ui.Image? acquire(String path) {
    final entry = _map.remove(path);
    if (entry == null) return null;
    _map[path] = entry; // bump to most-recently-used
    entry.refCount++;
    return entry.image;
  }

  /// Releases one reference. The image is NOT disposed here — it stays
  /// cached for reuse. Disposal only happens on eviction, and only when
  /// refCount has reached zero.
  void release(String path) {
    final entry = _map[path];
    if (entry == null) return;
    if (entry.refCount > 0) entry.refCount--;
  }

  /// Gets-or-starts extraction. Returns a Future that resolves to the image
  /// and increments its refCount exactly once on success.
  Future<ui.Image?> obtain(String path) {
    // Already cached?
    final cached = _map[path];
    if (cached != null) {
      _map.remove(path);
      _map[path] = cached;
      cached.refCount++;
      return Future.value(cached.image);
    }

    // In-flight? Share the same future.
    final existing = _inflight[path];
    if (existing != null) {
      return existing.then((img) {
        if (img != null) {
          final e = _map[path];
          if (e != null) e.refCount++;
        }
        return img;
      });
    }

    // Start extraction.
    final future = _extract(path);
    _inflight[path] = future;
    future.whenComplete(() => _inflight.remove(path));
    return future.then((img) {
      if (img != null) {
        final e = _map[path];
        if (e != null) e.refCount++;
      }
      return img;
    });
  }

  Future<ui.Image?> _extract(String path) async {
    try {
      final bytes = await getFirstPageAsImage(path);
      final decoded = await _decodeImage(bytes);
      if (decoded == null) return null;

      // Evict LRU entries whose refCount is 0 until under the cap.
      while (_map.length >= _maxEntries) {
        final victimKey = _map.keys.firstWhere(
          (k) => _map[k]!.refCount == 0,
          orElse: () => '',
        );
        if (victimKey.isEmpty) break; // all in use; allow temporary overflow
        final victim = _map.remove(victimKey)!;
        victim.image.dispose();
      }

      _map[path] = _CacheEntry(decoded);
      return decoded;
    } catch (_) {
      return null;
    }
  }

  void clear() {
    for (final e in _map.values) {
      if (e.refCount == 0) e.image.dispose();
    }
    _map.clear();
  }
}

class _CacheEntry {
  _CacheEntry(this.image);
  final ui.Image image;
  int refCount = 0;
}

Future<ui.Image?> _decodeImage(Uint8List? bytes) async {
  if (bytes == null || bytes.isEmpty) return null;
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  return frame.image;
}

/// PDF first-page thumbnail backed by a ref-counted, path-keyed cache.
/// Safe to instantiate many times for the same [documentPath]: the PDF is
/// extracted once, every instance paints the same shared image, and the
/// image is only disposed when no widget references it and it's evicted.
class NoteThumbnail extends StatefulWidget {
  const NoteThumbnail({
    super.key,
    this.documentPath = "assets/pdfs/sample.pdf",
  });

  final String documentPath;

  @override
  State<NoteThumbnail> createState() => _NoteThumbnailState();
}

class _NoteThumbnailState extends State<NoteThumbnail> {
  ui.Image? _pageImage;
  bool _acquired = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _resolveImage();
  }

  @override
  void didUpdateWidget(covariant NoteThumbnail old) {
    super.didUpdateWidget(old);
    if (old.documentPath != widget.documentPath) {
      _releaseCurrent();
      _resolveImage();
    }
  }

  void _resolveImage() {
    // Fast path: synchronous cache hit.
    final cached = _ThumbnailCache.instance.acquire(widget.documentPath);
    if (cached != null) {
      setState(() {
        _pageImage = cached;
        _acquired = true;
        _loading = false;
      });
      return;
    }

    // Cache miss: share the in-flight extraction.
    if (_loading) return;
    _loading = true;
    _ThumbnailCache.instance.obtain(widget.documentPath).then((img) {
      if (!mounted) return;
      setState(() {
        _pageImage = img;
        _acquired = img != null;
        _loading = false;
      });
    });
  }

  void _releaseCurrent() {
    if (_acquired) {
      _ThumbnailCache.instance.release(widget.documentPath);
      _acquired = false;
    }
  }

  @override
  void dispose() {
    _releaseCurrent();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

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
              Positioned.fill(
                child: CustomPaint(painter: BottomSheet(image: _pageImage)),
              ),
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

// ─── Painters unchanged ─────────────────────────────────────────────
class BottomSheet extends CustomPainter {
  const BottomSheet({this.r = SizeManager.large, this.image});

  final double r;
  final ui.Image? image;

  static const double bottomFactor = 1.0;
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
      ..lineTo(size.width - cut, 0)
      ..lineTo(size.width, cut)
      ..lineTo(size.width, bottom - r)
      ..quadraticBezierTo(size.width, bottom, size.width - r, bottom)
      ..lineTo(r, bottom)
      ..quadraticBezierTo(0, bottom, 0, bottom - r)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..close();

    canvas.drawShadow(path, Colors.black.withOpacity(0.4), 6.0, false);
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

  final double? r;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color.fromARGB(255, 250, 250, 250)
      ..style = PaintingStyle.fill;

    final radius = r ?? size.shortestSide * 0.18;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(radius, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - radius)
      ..close();

    canvas.drawShadow(path, Colors.black.withOpacity(0.4), 6.0, false);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant FoldedSheet oldDelegate) => oldDelegate.r != r;
}
