import 'package:flutter/material.dart';

class StyleManager {
  StyleManager._();

  static const darkHero = TextStyle(
    fontSize: 15,
    color: Color.fromARGB(255, 244, 244, 244),
    letterSpacing: 1,
  );
  static const darkHeroDesc = TextStyle(fontSize: 35, color: Colors.white);
  static const darkParagraph = TextStyle(
    fontSize: 18,
    color: Color.fromARGB(255, 214, 214, 214),
  );
  static const darkImage = TextStyle(fontSize: 16, color: Colors.white);
  static const darkCaption = TextStyle(fontSize: 16, color: Colors.white);
  static const darkHeader = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight(600),
    color: Colors.white,
  );

  static const lightHero = TextStyle(
    fontSize: 15,
    color: Colors.black,
    letterSpacing: 1,
  );
  static const lightHeroDesc = TextStyle(fontSize: 35, color: Colors.black);
  static const lightParagraph = TextStyle(fontSize: 18, color: Colors.black);
  static const lightImage = TextStyle(fontSize: 16, color: Colors.black);
  static const lightCaption = TextStyle(fontSize: 16, color: Colors.black);
  static const lightHeader = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight(600),
    color: Colors.black,
  );

  static const topBarTabLight = TextStyle(
    decoration: TextDecoration.none,
    fontSize: 15,
    color: Colors.black,
  );
  static const topBarTabDark = TextStyle(
    decoration: TextDecoration.none,
    fontSize: 15,
    color: Color.fromARGB(255, 248, 248, 248),
  );

  static final topBarIconSelected = const Color.fromARGB(255, 12, 0, 230);
  static final topBarTabSelected = TextStyle(
    decoration: TextDecoration.none,
    fontSize: 15,
    color: const Color.fromARGB(255, 12, 0, 230),
  );

  static final noteTitleLightMode = TextStyle(
    color: Colors.black,
    fontSize: 17,
  );
  static final noteTitleDarkMode = TextStyle(color: Colors.white, fontSize: 17);

  static final noteDescriptionLightMode = TextStyle(
    color: const Color.fromARGB(255, 38, 38, 38),
    fontSize: 14,
  );

  static final noteDescriptionDarkMode = TextStyle(
    color: const Color.fromARGB(255, 179, 179, 179),
    fontSize: 14,
  );

  static final darkModeContainer = const Color.fromARGB(255, 35, 35, 35);
  static final lightModeContainer = const Color.fromARGB(255, 232, 232, 232);

  static final leftTextStyleLightMode = TextStyle(
    color: Colors.black,
    fontSize: 16,
  );

  static final leftTextStyleDarkMode = TextStyle(
    color: Colors.white,
    fontSize: 16,
  );

  static final hintTextStyleLightMode = TextStyle(
    color: Colors.grey[600],
    fontSize: 16,
  );

  static final hintTextStyleDarkMode = TextStyle(
    color: Colors.grey[400],
    fontSize: 16,
  );
}
