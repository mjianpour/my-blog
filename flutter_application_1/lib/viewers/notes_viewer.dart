import 'package:flutter/material.dart';
import 'package:flutter_application_1/custom_made_widgets/note_thumbnail.dart';
import 'package:flutter_application_1/src/size_manager.dart';

class NotesViewer extends StatelessWidget {
  const NotesViewer({super.key});

  static const double cardPadding = SizeManager.small;
  static const double cardWidth = SizeManager.large * 13;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: cardWidth,
      height: cardWidth / 2,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.grey,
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Introduction to Quantum Mechanics.pdf"),
              Text("Physics"),
              Container(
                width: SizeManager.large * 2,
                height: SizeManager.medium * 1.5,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(SizeManager.small),
                ),
                child: Text("# QM"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
