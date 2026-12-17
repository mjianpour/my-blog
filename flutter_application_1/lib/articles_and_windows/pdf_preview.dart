import 'package:flutter/material.dart';
import 'package:flutter_application_1/buttons/back_button.dart';
import 'package:flutter_application_1/providers/theme_provider.dart';
import 'package:flutter_application_1/src/color_manager.dart';
import 'package:flutter_application_1/src/size_manager.dart';
import 'package:flutter_application_1/src/style_manager.dart';
import 'package:flutter_application_1/viewers/pdf_page_carousel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PdfPreview extends ConsumerStatefulWidget {
  const PdfPreview({super.key, required this.documentPath});

  final String documentPath;

  @override
  ConsumerState<PdfPreview> createState() => _PdfPreviewState();
}

class _PdfPreviewState extends ConsumerState<PdfPreview> {
  final PdfPageRenderer _renderer = PdfPageRenderer();
  int _pageCount = 0;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    try {
      final count = await _renderer.open(widget.documentPath);
      if (!mounted) return;
      setState(() {
        _pageCount = count;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _renderer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(isDarkMode);

    return Material(
      color: isDark
          ? ColorManager.appDarkBackground
          : ColorManager.appLightBackground,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final base = (constraints.maxWidth * 0.07).clamp(24.0, 360.0);

          double horizontalPadding;
          if (constraints.maxWidth > SizeManager.largeScreenWidth) {
            horizontalPadding = base * 3.0;
          } else if (constraints.maxWidth > SizeManager.smallScreenWidth) {
            horizontalPadding = base * 1.2;
          } else {
            horizontalPadding = base;
          }

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: PdfPack(
              isDark: isDark,
              loading: _loading,
              error: _error,
              pageCount: _pageCount,
              renderer: _renderer,
              documentPath: widget.documentPath,
            ),
          );
        },
      ),
    );
  }
}

class PdfPack extends StatelessWidget {
  const PdfPack({
    super.key,
    required this.isDark,
    required this.loading,
    required this.error,
    required this.pageCount,
    required this.renderer,
    required this.documentPath,
  });

  final bool isDark;
  final bool loading;
  final String? error;
  final int pageCount;
  final PdfPageRenderer renderer;
  final String documentPath;

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white : Colors.black;

    return DefaultTextStyle(
      style: TextStyle(
        color: textColor,
        decoration: TextDecoration.none,
        fontSize: 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height:
                SizeManager.globalVerticalPadding * 2 +
                SizeManager.topBarHeight,
            width: double.infinity,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              MyBackButton(isDark: isDark),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  fixedSize: Size(
                    SizeManager.topBarHeight * 4.2,
                    SizeManager.topBarHeight * 0.7,
                  ),
                  backgroundColor: StyleManager.topBarIconSelected,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      SizeManager.topBarHeight,
                    ),
                  ),
                ),
                onPressed: () {
                  // Download logic later
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.download_rounded, size: 18),
                    SizedBox(width: SizeManager.small),
                    Text(
                      'Download Full File',
                      style: TextStyle(
                        fontSize: 16,
                        decoration: TextDecoration.none,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: SizeManager.globalVerticalPadding * 0.7),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.zero,
              color: Colors.transparent,
              clipBehavior: Clip.none,
              child: _buildWindowContent(),
            ),
          ),
          if (!loading && error == null && pageCount > 0)
            Padding(
              padding: const EdgeInsets.only(top: SizeManager.small),
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  '${pageCount > 15 ? 15 : pageCount} pages preview',
                  style: TextStyle(
                    fontSize: 12,
                    decoration: TextDecoration.none,
                    color: isDark ? Colors.white60 : Colors.black54,
                  ),
                ),
              ),
            ),
          SizedBox(height: SizeManager.large * 4),
        ],
      ),
    );
  }

  Widget _buildWindowContent() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.picture_as_pdf_outlined,
                size: 56,
                color: isDark ? Colors.white30 : Colors.black26,
              ),
              const SizedBox(height: 12),
              Text(
                'Could not open the PDF',
                style: TextStyle(
                  fontSize: 16,
                  decoration: TextDecoration.none,
                  color: isDark ? Colors.white60 : Colors.black54,
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (pageCount == 0) {
      return const Center(
        child: Text(
          'Empty PDF',
          style: TextStyle(decoration: TextDecoration.none),
        ),
      );
    }
    return PdfPageCarousel(
      documentPath: documentPath,
      renderer: renderer,
      pageCount: pageCount,
      maxPages: 15,
    );
  }
}
