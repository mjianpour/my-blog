import 'package:flutter/material.dart';
import 'package:flutter_application_1/src/size_manager.dart';
import 'package:flutter_application_1/src/style_manager.dart';

class TextInputWidget extends StatelessWidget {
  const TextInputWidget({
    super.key,
    this.hintText = 'Enter a search term',
    this.leftText = 'e.g. From: ',
    this.isDarkMode = false,
  });

  final String hintText;
  final String leftText;
  final bool isDarkMode;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: SizeManager.largeScreenWidth,
      height: SizeManager.emailInputHeight,
      decoration: BoxDecoration(
        color: isDarkMode
            ? StyleManager.darkModeContainer
            : StyleManager.lightModeContainer,
        borderRadius: BorderRadius.circular(SizeManager.emailInputHeight),
      ),
      child: Row(
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: SizeManager.medium,
              right: SizeManager.small,
            ),
            child: Text(
              leftText,
              style: isDarkMode
                  ? StyleManager.leftTextStyleDarkMode
                  : StyleManager.leftTextStyleLightMode,
            ), // or keep a TextField here, but not const
          ),
          Expanded(
            child: TextField(
              style: isDarkMode
                  ? StyleManager
                        .hintTextStyleDarkMode // e.g. TextStyle(color: Colors.white)
                  : StyleManager
                        .hintTextStyleLightMode, // e.g. TextStyle(color: Colors.black87)
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: hintText,
                hintStyle: isDarkMode
                    ? StyleManager.hintTextStyleDarkMode
                    : StyleManager.hintTextStyleLightMode,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
