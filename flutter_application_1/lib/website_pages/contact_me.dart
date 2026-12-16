import 'package:flutter/material.dart';
import 'package:flutter_application_1/buttons/send_button.dart';
import 'package:flutter_application_1/custom_made_widgets/text_input_field.dart';
import 'package:flutter_application_1/providers/theme_provider.dart';
import 'package:flutter_application_1/src/size_manager.dart';
import 'package:flutter_application_1/src/style_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ContactMe extends ConsumerStatefulWidget {
  const ContactMe({super.key});

  @override
  ConsumerState<ContactMe> createState() => _ContactMeState();
}

class _ContactMeState extends ConsumerState<ContactMe> {
  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(isDarkMode);
    return LayoutBuilder(
      builder: (context, constraints) {
        final base = (constraints.maxWidth * 0.07).clamp(24.0, 360.0);

        // 1) page-level padding, identical to ResumePage
        EdgeInsets pagePadding;
        if (constraints.maxWidth > SizeManager.largeScreenWidth) {
          pagePadding = EdgeInsets.symmetric(horizontal: base * 3.0);
        } else if (constraints.maxWidth > SizeManager.smallScreenWidth) {
          pagePadding = EdgeInsets.symmetric(horizontal: base * 1.2);
        } else {
          pagePadding = EdgeInsets.symmetric(horizontal: base);
        }

        // 2) ArticleViewer's inner wrapper: SizeManager.large unless small screen
        final isSmallScreen =
            constraints.maxWidth <= SizeManager.smallScreenWidth;
        final innerPadding = EdgeInsets.symmetric(
          horizontal: isSmallScreen ? 0 : SizeManager.large,
        );

        final form = Padding(
          padding: innerPadding,
          child: ContactMePagefields(isDark: isDark),
        );

        // keep the vertical centering you had for small screens
        return Padding(
          padding: pagePadding,
          child: Column(
            children: [
              Expanded(child: Container(height: double.infinity)),
              form,
              Expanded(child: Container(height: double.infinity)),
            ],
          ),
        );
      },
    );
  }
}

class ContactMePagefields extends StatelessWidget {
  const ContactMePagefields({super.key, required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: SizeManager.large * 2),
        TextInputWidget(
          isDarkMode: isDark,
          leftText: "From: ",
          hintText: "someone@example.com",
        ),
        const SizedBox(height: SizeManager.medium),
        TextInputWidget(
          isDarkMode: isDark,
          leftText: "To:     ",
          hintText: "jianpourmohamadjavad@gmail.com",
        ),
        const SizedBox(height: SizeManager.medium),
        Container(
          width: SizeManager.largeScreenWidth,
          decoration: BoxDecoration(
            color: isDark
                ? StyleManager.darkModeContainer
                : StyleManager.lightModeContainer,
            borderRadius: BorderRadius.circular(SizeManager.medium),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 200, maxHeight: 400),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 200, maxHeight: 400),
              child: TextField(
                textAlignVertical: TextAlignVertical.top,
                style: isDark
                    ? StyleManager.hintTextStyleDarkMode
                    : StyleManager.hintTextStyleLightMode,
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: SizeManager.medium,
                    vertical: SizeManager.medium,
                  ),
                  hintText: "Type your message here...",
                  hintStyle: isDark
                      ? StyleManager.hintTextStyleDarkMode
                      : StyleManager.hintTextStyleLightMode,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: SizeManager.medium),
        const SizedBox(), // Spacer to push the button to the right
        Align(alignment: Alignment.centerRight, child: SendButton()),
        const SizedBox(height: SizeManager.large),
      ],
    );
  }
}
