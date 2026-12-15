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
    return Center(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double maxWidth = constraints.maxWidth;

          // Base padding scales with width, then a multiplier is applied
          // per breakpoint. The final value is clamped so it never exceeds
          // a sane upper bound on very wide screens.
          final double basePadding = maxWidth * 0.07;

          final double multiplier;
          if (maxWidth > SizeManager.largeScreenWidth) {
            multiplier = 4.0;
          } else if (maxWidth > SizeManager.smallScreenWidth) {
            multiplier = 1.2;
          } else {
            multiplier = 1.0;
          }

          final double horizontalPadding = (basePadding * multiplier).clamp(
            24.0,
            360.0,
          );

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: SizeManager.large),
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
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: 200,
                    maxHeight: 400,
                  ),
                  child: TextField(
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    decoration: InputDecoration(
                      hintText: "Type your message here...",
                      hintStyle: isDark
                          ? StyleManager.hintTextStyleDarkMode
                          : StyleManager.hintTextStyleLightMode,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(SizeManager.medium),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: SizeManager.medium),
                Row(
                  children: [
                    Expanded(
                      child: const SizedBox(),
                    ), // Spacer to push the button to the right
                    SendButton(),
                  ],
                ),
                const SizedBox(height: SizeManager.large),
              ],
            ),
          );
        },
      ),
    );
  }
}
