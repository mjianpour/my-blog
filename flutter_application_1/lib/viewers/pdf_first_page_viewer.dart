import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';

/// Extract the first page of the PDF and return PNG image bytes.
///
/// - On Web: [pdfPath] must be an asset path declared in pubspec.yaml,
///   e.g. 'assets/sample.pdf'.
/// - On other platforms: [pdfPath] can be a local file path.
Future<Uint8List?> getFirstPageAsImage(String pdfPath) async {
  PdfDocument? document;
  PdfPage? page;

  try {
    if (kIsWeb) {
      document = await PdfDocument.openAsset(pdfPath);
    } else {
      document = await PdfDocument.openFile(pdfPath);
    }

    page = await document.getPage(1);

    final pageImage = await page.render(
      width: page.width * 2.0,
      height: page.height * 2.0,
      format: PdfPageImageFormat.png,
    );

    final bytes = pageImage?.bytes;
    await page.close();
    page = null;

    return bytes;
  } catch (e, stackTrace) {
    debugPrint('PDF render failed: $e');
    debugPrint('$stackTrace');
    return null;
  } finally {
    await page?.close();
    await document?.close();
  }
}

class FirstPageViewer extends StatefulWidget {
  final String pdfPath;

  const FirstPageViewer({super.key, required this.pdfPath});

  @override
  State<FirstPageViewer> createState() => _FirstPageViewerState();
}

class _FirstPageViewerState extends State<FirstPageViewer> {
  Uint8List? _imageBytes;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPreview();
  }

  Future<void> _loadPreview() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _imageBytes = null;
    });

    final bytes = await getFirstPageAsImage(widget.pdfPath);

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _imageBytes = bytes;
      if (bytes == null || bytes.isEmpty) {
        _error = 'Could not render the PDF first page.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Project Viewer')),
      body: Center(child: _buildContent()),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const CircularProgressIndicator();
    }

    if (_error != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_error!, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _loadPreview, child: const Text('Retry')),
        ],
      );
    }

    return InteractiveViewer(
      maxScale: 4.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Container(
          color: Colors.white,
          child: Image.memory(
            _imageBytes!,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) =>
                const Text('Failed to display the image.'),
          ),
        ),
      ),
    );
  }
}
