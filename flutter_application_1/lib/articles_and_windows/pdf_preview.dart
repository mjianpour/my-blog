import 'package:flutter/material.dart';
import 'package:flutter_application_1/buttons/back_button.dart';
import 'package:flutter_application_1/providers/theme_provider.dart';
import 'package:flutter_application_1/src/color_manager.dart';
import 'package:flutter_application_1/src/size_manager.dart';
import 'package:flutter_application_1/src/style_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PdfPreview extends ConsumerStatefulWidget {
  const PdfPreview({super.key});

  @override
  ConsumerState<PdfPreview> createState() => _PdfPreviewState();
}

class _PdfPreviewState extends ConsumerState<PdfPreview> {
  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(isDarkMode);
    return Container(
      color: isDark
          ? ColorManager.appDarkBackground
          : ColorManager.appLightBackground,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final base = (constraints.maxWidth * 0.07).clamp(24.0, 360.0);

          if (constraints.maxWidth > SizeManager.largeScreenWidth) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: base * 3.0),
              child: PdfPack(isDark: isDark),
            );
          } else if (constraints.maxWidth > SizeManager.smallScreenWidth) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: base * 1.2),
              child: PdfPack(isDark: isDark),
            );
          } else {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: base),
              child: PdfPack(isDark: isDark),
            );
          }
        },
      ),
    );
  }
}

class PdfPack extends StatelessWidget {
  const PdfPack({super.key, required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height:
              SizeManager.globalVerticalPadding * 2 + SizeManager.topBarHeight,
          width: double.infinity,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            MyBackButton(isDark: isDark),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                fixedSize: const Size(
                  SizeManager.topBarHeight * 3.7,
                  SizeManager.topBarHeight * 0.7,
                ),
                backgroundColor:
                    StyleManager.topBarIconSelected, // background color
                foregroundColor: Colors.white, // text/icon color
              ),
              onPressed: () {
                // Logic executed when pressed
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.download_rounded),
                  const SizedBox(width: SizeManager.small),
                  const Text('Download File', style: TextStyle(fontSize: 16)),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: SizeManager.globalVerticalPadding * 0.7),
        Expanded(
          // ← wrap in Expanded
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark
                  ? StyleManager.darkModeContainer
                  : StyleManager.lightModeContainer,
              borderRadius: BorderRadius.circular(SizeManager.large),
            ),
          ),
        ),
        SizedBox(height: SizeManager.large * 4),
      ],
    );
  }
}
