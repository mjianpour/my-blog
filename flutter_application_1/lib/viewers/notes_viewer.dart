import 'package:flutter/material.dart';
import 'package:flutter_application_1/articles_and_windows/pdf_preview.dart';
import 'package:flutter_application_1/buttons/download_button.dart';
import 'package:flutter_application_1/custom_made_widgets/note_tag.dart';
import 'package:flutter_application_1/custom_made_widgets/note_thumbnail.dart';
import 'package:flutter_application_1/providers/theme_provider.dart';
import 'package:flutter_application_1/src/size_manager.dart';
import 'package:flutter_application_1/src/style_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotesViewer extends ConsumerWidget {
  const NotesViewer({
    super.key,
    required this.path,
    required this.subject,
    required this.tags,
  });

  final String path;
  final String subject;
  final List<String> tags;

  static const double cardPadding = SizeManager.small;
  static const double cardWidth = SizeManager.large * 13;

  /// Derive title from path: strip directory and .pdf extension.
  String get _title {
    final fileName = path.split('/').last;
    return fileName.replaceAll(RegExp(r'\.pdf$', caseSensitive: false), '');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(isDarkMode);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => PdfPreview()),
        );
      },
      child: Container(
        width: cardWidth,
        height: cardWidth / 2,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: isDark
              ? StyleManager.darkModeContainer
              : StyleManager.lightModeContainer,
          borderRadius: BorderRadius.circular(SizeManager.large),
        ),
        padding: const EdgeInsets.all(cardPadding),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: cardWidth * 0.3,
              height: cardWidth / 2,
              child: NoteThumbnail(documentPath: path),
            ),
            SizedBox(width: SizeManager.small),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$_title.pdf',
                    softWrap: true,
                    style: isDark
                        ? StyleManager.noteTitleDarkMode
                        : StyleManager.noteTitleLightMode,
                  ),
                  Text(
                    'Subject: $subject',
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
      ),
    );
  }
}
