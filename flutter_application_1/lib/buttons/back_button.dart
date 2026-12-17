import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_application_1/src/size_manager.dart';
import 'package:flutter_application_1/src/style_manager.dart';

class MyBackButton extends StatelessWidget {
  const MyBackButton({super.key, required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        width: SizeManager.topBarHeight * 0.9,
        height: SizeManager.topBarHeight * 0.9,
        decoration: BoxDecoration(
          color: isDark
              ? StyleManager.darkModeContainer
              : StyleManager.lightModeContainer,
          borderRadius: BorderRadius.circular(SizeManager.topBarHeight),
        ),
        child: Icon(
          Icons.arrow_back_rounded,
          color: isDark ? Colors.white : Colors.black,
        ),
      ),
    );
  }
}
