import 'package:flutter/material.dart';
import 'package:flutter_application_1/articles_and_windows/pdf_preview.dart';
import 'package:flutter_application_1/src/size_manager.dart';

class NoteDownloadButton extends StatefulWidget {
  const NoteDownloadButton({super.key, required this.isDark});

  final bool isDark;

  @override
  State<NoteDownloadButton> createState() => _NoteDownloadButtonState();
}

class _NoteDownloadButtonState extends State<NoteDownloadButton> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: SizeManager.large * 1.5,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: widget.isDark
              ? Color.fromARGB(255, 188, 188, 188)
              : Color.fromARGB(255, 54, 54, 54), // background color
          foregroundColor: Colors.white, // text/icon color
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => PdfPreview()),
          );
        },
        child: Text(
          "Download & Preview",
          style: TextStyle(color: widget.isDark ? Colors.black : Colors.white),
        ),
      ),
    );
  }
}
