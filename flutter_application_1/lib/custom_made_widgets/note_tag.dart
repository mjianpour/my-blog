import 'package:flutter/material.dart';
import 'package:flutter_application_1/src/color_manager.dart';
import 'package:flutter_application_1/src/size_manager.dart';

class NoteTag extends StatelessWidget {
  const NoteTag({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ColorManager.noteCardTag,
        borderRadius: BorderRadius.circular(SizeManager.large),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: SizeManager.small,
        vertical: SizeManager.tiny / 2,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          style: const TextStyle(fontSize: 17),
        ),
      ),
    );
  }
}
