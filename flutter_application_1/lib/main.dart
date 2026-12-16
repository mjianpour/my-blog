import 'package:flutter_application_1/src/color_manager.dart';
import 'package:flutter_application_1/src/threshold_page_scroll_physics.dart';
import 'package:flutter_lazy_load_web/flutter_lazy_load_web.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/buttons/extended_dark_switch.dart';
import 'package:flutter_application_1/buttons/language_switcher.dart';
import 'package:flutter_application_1/custom_made_widgets/top_bar.dart';
import 'package:flutter_application_1/providers/tab_provider.dart';
import 'package:flutter_application_1/src/size_manager.dart';
import 'package:flutter_application_1/website_pages/contact_me.dart'
    deferred as contact_me;
import 'package:flutter_application_1/website_pages/notes.dart'
    deferred as notes;
import 'package:flutter_application_1/website_pages/projects.dart'
    deferred as projects;
import 'package:flutter_application_1/website_pages/resume.dart'
    deferred as resume;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_1/providers/theme_provider.dart';

void main() {
  runApp(const ProviderScope(child: MainApp()));
}

class MainApp extends ConsumerStatefulWidget {
  const MainApp({super.key});

  @override
  ConsumerState<MainApp> createState() => _MainAppState();
}

class _MainAppState extends ConsumerState<MainApp> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: ref.read(tabIndex));
    _preloadAdjacent(ref.read(tabIndex));
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int target) {
    if (!_pageController.hasClients) return;
    if (_pageController.page?.round() == target) return;
    _pageController.jumpToPage(target);
  }

  void _preloadAdjacent(int index) {
    final loaders = <LibraryLoader>[];
    if (index > 0) loaders.add(_loaderFor(index - 1));
    if (index < 3) loaders.add(_loaderFor(index + 1));
    if (loaders.isNotEmpty) {
      DeferredWidget.preloadAll(loaders);
    }
  }

  LibraryLoader _loaderFor(int index) {
    switch (index) {
      case 0:
        return resume.loadLibrary;
      case 1:
        return notes.loadLibrary;
      case 2:
        return projects.loadLibrary;
      default:
        return contact_me.loadLibrary;
    }
  }

  /// Bottom-right controls.
  /// - Small screens: [LanguageSwitcher] (small) + [DarkModeSwitch].
  /// - Large screens: only [DarkModeSwitch].
  /// Exactly one of these is ever built, so nothing is duplicated.
  Widget _buildBottomControls(bool isSmall) {
    if (isSmall) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          LanguageSwitcher(languageSwitcherWidth: SizeManager.topBarHeight),
          const SizedBox(width: SizeManager.small),
          const Padding(
            padding: EdgeInsets.only(
              top: SizeManager.globalVerticalPadding,
              right: SizeManager.globalVerticalPadding,
              bottom: SizeManager.globalVerticalPadding,
            ),
            child: DarkModeSwitch(),
          ),
        ],
      );
    }

    return const Padding(
      padding: EdgeInsets.all(SizeManager.globalVerticalPadding * 1.5),
      child: DarkModeSwitch(),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Provider -> PageView (instant jump, no sliding)
    ref.listen<int>(tabIndex, (previous, next) {
      _goToPage(next);
    });

    final isDark = ref.watch(isDarkMode);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmall = constraints.maxWidth < SizeManager.smallScreenWidth;

        return MaterialApp(
          theme: isDark
              ? ThemeData(
                  scaffoldBackgroundColor: ColorManager.appDarkBackground,
                )
              : ThemeData(
                  scaffoldBackgroundColor: ColorManager.appLightBackground,
                ),
          // Everything that must stay visible above pushed routes
          // (TopBar, language switcher, dark mode switch) lives here,
          // in a Stack above the Navigator.
          builder: (context, child) {
            return Stack(
              children: [
                // Navigator + all routes, underneath.
                child!,

                // TopBar pinned to the top.
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    bottom: false,
                    child: Material(
                      type: MaterialType.transparency,
                      child: Padding(
                        padding: const EdgeInsets.only(
                          left: SizeManager.medium,
                          right: SizeManager.medium,
                          top: SizeManager.globalVerticalPadding,
                        ),
                        child: const TopBar(),
                      ),
                    ),
                  ),
                ),

                // Bottom-right controls: dark mode switch always,
                // language switcher only on small screens (to its left).
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: SafeArea(
                    top: false,
                    left: false,
                    child: Material(
                      type: MaterialType.transparency,
                      child: _buildBottomControls(isSmall),
                    ),
                  ),
                ),
              ],
            );
          },
          home: Scaffold(
            body: PageView(
              controller: _pageController,
              scrollDirection: Axis.horizontal,
              physics: const ThresholdPageScrollPhysics(
                parent: PageScrollPhysics(),
                threshold: 60.0, // logical pixels of drag required
              ),
              onPageChanged: (index) {
                ref.read(tabIndex.notifier).state = index;
                _preloadAdjacent(index);
              },
              children: [
                DeferredWidget(
                  resume.loadLibrary,
                  () => SingleChildScrollView(child: resume.ResumePage()),
                ),
                DeferredWidget(
                  notes.loadLibrary,
                  () => SingleChildScrollView(child: notes.Notes()),
                ),
                DeferredWidget(projects.loadLibrary, () => projects.Projects()),
                DeferredWidget(
                  contact_me.loadLibrary,
                  () => contact_me.ContactMe(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
