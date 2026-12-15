import 'package:flutter/material.dart';
import 'package:flutter_application_1/src/size_manager.dart';
import 'package:flutter_application_1/src/style_manager.dart';

class SendButton extends StatefulWidget {
  const SendButton({super.key});

  @override
  State<SendButton> createState() => _SendButtonState();
}

class _SendButtonState extends State<SendButton> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: SizeManager.emailInputHeight * 1.4,
      height: SizeManager.emailInputHeight * 0.7,
      decoration: BoxDecoration(
        color: StyleManager.topBarIconSelected,
        borderRadius: BorderRadius.all(Radius.circular(25)),
      ),
      child: Center(
        child: Text(
          "Send",
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
      ),
    );
  }
}
