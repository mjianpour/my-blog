import 'package:flutter/material.dart';
import 'package:flutter_application_1/articles_and_windows/pdf_preview.dart';
import 'package:flutter_application_1/providers/theme_provider.dart';
import 'package:flutter_application_1/src/size_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NoteDownloadButton extends ConsumerWidget {
  const NoteDownloadButton({super.key, required this.documentPath});

  final String documentPath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(isDarkMode);

    return SizedBox(
      width: double.infinity,
      height: SizeManager.large * 1.5,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: isDark
              ? const Color.fromARGB(255, 188, 188, 188)
              : const Color.fromARGB(255, 54, 54, 54),
          foregroundColor: Colors.white,
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PdfPreview(documentPath: documentPath),
            ),
          );
        },
        child: Text(
          'Download & Preview',
          style: TextStyle(color: isDark ? Colors.black : Colors.white),
        ),
      ),
    );
  }
}
