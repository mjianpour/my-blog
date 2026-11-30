import 'package:flutter/material.dart';
import 'package:flutter_application_1/buttons/download_button.dart';
import 'package:flutter_application_1/custom_made_widgets/note_tag.dart';
import 'package:flutter_application_1/custom_made_widgets/note_thumbnail.dart';
import 'package:flutter_application_1/providers/theme_provider.dart';
import 'package:flutter_application_1/src/size_manager.dart';
import 'package:flutter_application_1/src/style_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfx/pdfx.dart';

class NotesViewer extends ConsumerWidget {
  const NotesViewer({super.key});

  static const double cardPadding = SizeManager.small;
  static const double cardWidth = SizeManager.large * 13;

  static const List<String> tags = [
    "# QM",
    "# Introduction",
    "# Undergraduate",
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(isDarkMode);
    final pdfPinchController = PdfControllerPinch(
      document: PdfDocument.openAsset('assets/sample.pdf'),
    );
    return Container(
      width: cardWidth,
      height: cardWidth / 2,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: isDark
            ? const Color.fromARGB(255, 35, 35, 35)
            : const Color.fromARGB(255, 232, 232, 232),
        borderRadius: BorderRadius.circular(SizeManager.large),
      ),
      padding: const EdgeInsets.all(cardPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: cardWidth * 0.3,
            height: cardWidth / 2,
            child: NoteThumbnail(documentWidth: cardWidth * 0.3),
          ),
          SizedBox(width: SizeManager.small),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Introduction to Quantum Mechanics.pdf",
                  softWrap: true,
                  style: isDark
                      ? StyleManager.noteTitleDarkMode
                      : StyleManager.noteTitleLightMode,
                ),
                Text(
                  "Subject: Physics",
                  style: isDark
                      ? StyleManager.noteDescriptionDarkMode
                      : StyleManager.noteDescriptionLightMode,
                ),
                SizedBox(
                  height: SizeManager.large * 0.9,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: tags.length,
                    separatorBuilder: (_, __) =>
                        SizedBox(width: SizeManager.tiny),
                    itemBuilder: (context, i) => NoteTag(label: tags[i]),
                  ),
                ),
                NoteDownloadButton(isDark: isDark),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
