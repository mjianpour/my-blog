import 'package:flutter/material.dart';
import 'package:flutter_application_1/providers/theme_provider.dart';
import 'package:flutter_application_1/src/color_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PdfPreview extends ConsumerStatefulWidget {
  const PdfPreview({super.key});

  @override
  ConsumerState<PdfPreview> createState() => _PdfPreviewState();
}

class _PdfPreviewState extends ConsumerState<PdfPreview> {
  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(isDarkMode);
    return Container(
      color: isDark
          ? ColorManager.appDarkBackground
          : ColorManager.appLightBackground,
      child: const Center(
        child: Text(
          'PDF Preview Placeholder',
          style: TextStyle(fontSize: 24, color: Colors.black54),
        ),
      ),
    );
  }
}
