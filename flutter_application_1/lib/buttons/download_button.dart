import 'package:flutter/material.dart';
import 'package:flutter_application_1/src/size_manager.dart';

class NoteDownloadButton extends StatefulWidget {
  const NoteDownloadButton({super.key});

  @override
  State<NoteDownloadButton> createState() => _NoteDownloadButtonState();
}

class _NoteDownloadButtonState extends State<NoteDownloadButton> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: SizeManager.large * 1.5,
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 54, 54, 54),
        borderRadius: BorderRadius.circular(SizeManager.large),
      ),
      child: Center(
        child: Text(
          "Download & Preview",
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}
