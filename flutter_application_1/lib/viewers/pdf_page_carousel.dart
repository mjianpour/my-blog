import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/src/size_manager.dart';
import 'package:pdfx/pdfx.dart';

/// Owns the PDF document and an in-memory page→PNG cache.
class PdfPageRenderer {
  PdfPageRenderer();

  PdfDocument? _doc;
  final Map<int, Uint8List> _cache = {};

  bool get isReady => _doc != null;

  Future<int> open(String assetPath) async {
    _doc = await PdfDocument.openAsset(assetPath);
    return _doc!.pagesCount;
  }

  Future<Uint8List?> renderPage(int pageNumber) async {
    final cached = _cache[pageNumber];
    if (cached != null) return cached;

    final doc = _doc;
    if (doc == null) return null;

    try {
      final page = await doc.getPage(pageNumber);
      final img = await page.render(
        width: page.width * 2,
        height: page.height * 2,
        format: PdfPageImageFormat.png,
      );
      await page.close();
      if (img == null) return null;
      _cache[pageNumber] = img.bytes;
      return img.bytes;
    } catch (_) {
      return null;
    }
  }

  Future<void> dispose() async {
    _cache.clear();
    await _doc?.close();
    _doc = null;
  }
}

/// Horizontal stacked carousel of the first [maxPages] pages of a PDF.
///
/// The active page sits on top, largest. Adjacent pages peek out from behind
/// it, scaled down, translated down slightly, and dimmed. Nothing is clipped
/// except at the physical screen edge.
class PdfPageCarousel extends StatefulWidget {
  const PdfPageCarousel({
    super.key,
    required this.documentPath,
    required this.renderer,
    required this.pageCount,
    this.maxPages = 15,
  });

  final String documentPath;
  final PdfPageRenderer renderer;
  final int pageCount;
  final int maxPages;

  @override
  State<PdfPageCarousel> createState() => _PdfPageCarouselState();
}

class _PdfPageCarouselState extends State<PdfPageCarousel> {
  late PageController _controller;
  int _current = 0;
  double _pageOffset = 0;

  int get _displayCount => widget.pageCount.clamp(0, widget.maxPages);

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 0.78);
    _controller.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final newFraction = _viewportFractionFor(context);
    if (_controller.viewportFraction != newFraction) {
      _controller.removeListener(_onScroll);
      _controller.dispose();
      _controller = PageController(viewportFraction: newFraction)
        ..addListener(_onScroll);
    }
  }

  double _viewportFractionFor(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < SizeManager.smallScreenWidth) return 0.86;
    if (width < SizeManager.largeScreenWidth) return 0.78;
    return 0.66;
  }

  void _onScroll() {
    if (!_controller.hasClients) return;
    final page = _controller.page ?? _controller.initialPage.toDouble();
    if (page != _pageOffset) {
      setState(() => _pageOffset = page);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_displayCount == 0) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isLarge = constraints.maxWidth > SizeManager.largeScreenWidth;
        final isMedium = constraints.maxWidth > SizeManager.smallScreenWidth;

        // Issue #4: tighter gap on large screens.
        final horizontalGap = isLarge ? 0.0 : (isMedium ? 2.0 : 4.0);

        const maxScaleDrop = 0.14;
        const maxYOffsetFactor = 0.045;
        final maxYOffset = constraints.maxHeight * maxYOffsetFactor;

        return PageView.builder(
          controller: _controller,
          itemCount: _displayCount,
          clipBehavior: Clip.none,
          physics: const BouncingScrollPhysics(),
          onPageChanged: (i) => setState(() => _current = i),
          itemBuilder: (context, index) {
            final delta = (index - _pageOffset).abs().clamp(0.0, 1.0);
            final eased = Curves.easeOutCubic.transform(delta);

            final scale = 1.0 - (maxScaleDrop * eased);
            final dy = maxYOffset * eased;

            // Slight horizontal pull-in for adjacent pages (negative offset is
            // fine on Transform, unlike Padding). This overlaps neighbours
            // behind the active page instead of leaving a visible gap.
            final pullIn = isLarge ? -12.0 * eased : 0.0;

            final opacity = (1.0 - 0.25 * eased).clamp(0.0, 1.0);

            return Transform.translate(
              offset: Offset(pullIn, dy),
              child: Transform.scale(
                scale: scale,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalGap),
                  child: Opacity(
                    opacity: opacity,
                    child: PdfPageImage(
                      renderer: widget.renderer,
                      pageNumber: index + 1,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// Renders one PDF page filling the available space, keeping aspect ratio,
/// with rounded corners and subtle elevation shadow.
class PdfPageImage extends StatefulWidget {
  const PdfPageImage({
    super.key,
    required this.renderer,
    required this.pageNumber,
    this.borderRadius = 14.0,
  });

  final PdfPageRenderer renderer;
  final int pageNumber;
  final double borderRadius;

  @override
  State<PdfPageImage> createState() => _PdfPageImageState();
}

class _PdfPageImageState extends State<PdfPageImage> {
  Uint8List? _bytes;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final b = await widget.renderer.renderPage(widget.pageNumber);
    if (!mounted) return;
    setState(() {
      _bytes = b;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    if (_bytes == null) {
      return const Center(child: Icon(Icons.error_outline, size: 32));
    }

    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.contain,
        alignment: Alignment.center,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            child: Image.memory(
              _bytes!,
              fit: BoxFit.contain,
              gaplessPlayback: true,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
      ),
    );
  }
}
