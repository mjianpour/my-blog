import 'package:flutter/material.dart';
import 'package:flutter_application_1/src/size_manager.dart';
import 'package:flutter_application_1/viewers/notes_viewer.dart';

class Notes extends StatefulWidget {
  const Notes({super.key});

  @override
  State<Notes> createState() => _NotesState();
}

class _NotesState extends State<Notes> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  static const _notes = [
    (
      path: 'assets/pdfs/sample.pdf',
      subject: 'Physics',
      tags: ['# QM', '# Introduction', '# Undergraduate'],
    ),
    (
      path: 'assets/pdfs/sample.pdf',
      subject: 'Physics',
      tags: ['# QM', '# Introduction', '# Undergraduate'],
    ),
    (
      path: 'assets/pdfs/sample.pdf',
      subject: 'Physics',
      tags: ['# QM', '# Introduction', '# Undergraduate'],
    ),
    (
      path: 'assets/pdfs/sample.pdf',
      subject: 'Physics',
      tags: ['# QM', '# Introduction', '# Undergraduate'],
    ),
    (
      path: 'assets/pdfs/sample.pdf',
      subject: 'Physics',
      tags: ['# QM', '# Introduction', '# Undergraduate'],
    ),
    (
      path: 'assets/pdfs/sample.pdf',
      subject: 'Physics',
      tags: ['# QM', '# Introduction', '# Undergraduate'],
    ),
    (
      path: 'assets/pdfs/sample.pdf',
      subject: 'Physics',
      tags: ['# QM', '# Introduction', '# Undergraduate'],
    ),
    (
      path: 'assets/pdfs/sample.pdf',
      subject: 'Physics',
      tags: ['# QM', '# Introduction', '# Undergraduate'],
    ),
    (
      path: 'assets/pdfs/sample.pdf',
      subject: 'Physics',
      tags: ['# QM', '# Introduction', '# Undergraduate'],
    ),
    (
      path: 'assets/pdfs/sample.pdf',
      subject: 'Physics',
      tags: ['# QM', '# Introduction', '# Undergraduate'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    super.build(context); // required by AutomaticKeepAliveClientMixin

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPadding = (constraints.maxWidth * 0.07).clamp(
          24.0,
          360.0,
        );
        return Column(
          children: [
            SizedBox(height: SizeManager.large * 5),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: constraints.maxWidth < SizeManager.smallScreenWidth
                    ? horizontalPadding
                    : constraints.maxWidth > SizeManager.largeScreenWidth
                    ? horizontalPadding * 2.0
                    : horizontalPadding,
              ),
              child: Wrap(
                spacing: SizeManager.medium,
                runSpacing: SizeManager.medium,
                children: _notes
                    .map(
                      (n) => NotesViewer(
                        path: n.path,
                        subject: n.subject,
                        tags: n.tags,
                      ),
                    )
                    .toList(),
              ),
            ),
            SizedBox(height: SizeManager.large),
          ],
        );
      },
    );
  }
}
