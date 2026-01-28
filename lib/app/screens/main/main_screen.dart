import 'package:flutter/material.dart';
import '../../../core/constants/constant.dart';
import '../../../services/media_service.dart';

import '../dictation/dictation_screen.dart';
import '../media_list/media_list_screen.dart';
import '../vocabulary/vocabulary_screen.dart';
import '../setting/setting_screen.dart';
import 'components/navigation_bar.dart';
import 'components/navigation_transition.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _HomeState();
}

class _HomeState extends State<MainScreen> with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  late final AnimationController controller;
  late final CurvedAnimation railAnimation;
  late final PageController _pageController;
  bool controllerInitialized = false;
  bool showMediumSizeLayout = false;
  bool showLargeSizeLayout = false;

  int screenIndex = ScreenSelected.dictation.value;

  @override
  initState() {
    super.initState();
    controller = AnimationController(
      duration: Duration(milliseconds: transitionLength.toInt() * 2),
      value: 0,
      vsync: this,
    );
    railAnimation = CurvedAnimation(
      parent: controller,
      curve: const Interval(0.5, 1.0),
    );
    _pageController = PageController(initialPage: screenIndex);
    MediaService().currentMedia.addListener(_onMediaChange);
  }

  @override
  void dispose() {
    MediaService().currentMedia.removeListener(_onMediaChange);
    controller.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onMediaChange() {
    if (MediaService().currentMedia.value != null) {
      if (screenIndex != ScreenSelected.dictation.value) {
        handleScreenChanged(ScreenSelected.dictation.value);
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final double width = MediaQuery.of(context).size.width;
    final AnimationStatus status = controller.status;
    if (width > mediumWidthBreakpoint) {
      if (width > largeWidthBreakpoint) {
        showMediumSizeLayout = false;
        showLargeSizeLayout = true;
      } else {
        showMediumSizeLayout = true;
        showLargeSizeLayout = false;
      }
      if (status != AnimationStatus.forward &&
          status != AnimationStatus.completed) {
        controller.forward();
      }
    } else {
      showMediumSizeLayout = false;
      showLargeSizeLayout = false;
      if (status != AnimationStatus.reverse &&
          status != AnimationStatus.dismissed) {
        controller.reverse();
      }
    }
    if (!controllerInitialized) {
      controllerInitialized = true;
      controller.value = width > mediumWidthBreakpoint ? 1 : 0;
    }
  }

  // void handleScreenChanged(int screenSelected) {
  //   setState(() {
  //     screenIndex = screenSelected;
  //   });
  // }

  final List<Widget> _pages = [
    const DictationScreen(),
    const MediaListScreen(),
    const VocabularyScreen(),
    const SettingScreen(),
  ];
  Widget createScreenFor(
    ScreenSelected screenSelected,
    bool showNavBarExample,
  ) {
    return PageView(
      controller: _pageController,
      physics: const NeverScrollableScrollPhysics(), // 禁用滑动
      onPageChanged: handleScreenChanged,
      children: _pages,
    );
  }

  void handleScreenChanged(int screenSelected) {
    setState(() {
      screenIndex = screenSelected;
      // _pageController.animateToPage(screenIndex,
      //     duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      _pageController.jumpToPage(screenIndex);
    });
  }

  Widget _expandedTrailingActions() => Container(
    constraints: const BoxConstraints.tightFor(width: 100),
    padding: const EdgeInsets.symmetric(horizontal: 30),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [const Divider()],
    ),
  );

  Widget _trailingActions() =>
      Column(mainAxisAlignment: MainAxisAlignment.end, children: []);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return NavigationTransition(
          scaffoldKey: scaffoldKey,
          animationController: controller,
          railAnimation: railAnimation,
          // appBar: createAppBar(),
          body: SafeArea(
            top: true,
            bottom: false,
            child: createScreenFor(
              ScreenSelected.values[screenIndex],
              controller.value == 1,
            ),
          ),
          navigationRail: NavigationRail(
            extended: showLargeSizeLayout,
            backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
            indicatorColor: Theme.of(context).colorScheme.secondaryContainer,
            minExtendedWidth: 240,
            groupAlignment: 0.0,
            destinations: getNavRailDestinations(context),
            selectedIndex: screenIndex,
            onDestinationSelected: (index) {
              setState(() {
                screenIndex = index;
                handleScreenChanged(screenIndex);
              });
            },
            selectedLabelTextStyle:
                Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
            unselectedLabelTextStyle:
                Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.normal,
                    ),
            labelType: showLargeSizeLayout
                ? NavigationRailLabelType.none
                : NavigationRailLabelType.all,
            leading: showLargeSizeLayout
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 32),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.play_circle_fill_rounded,
                          color: Theme.of(context).colorScheme.primary,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'LearnTube',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox(height: 30),
            trailing: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: showLargeSizeLayout
                  ? _expandedTrailingActions()
                  : _trailingActions(),
            ),
          ),
          navigationBar: NavigationBars(
            onSelectItem: (index) {
              setState(() {
                screenIndex = index;
                handleScreenChanged(screenIndex);
              });
            },
            selectedIndex: screenIndex,
          ),
        );
      },
    );
  }
}

List<NavigationRailDestination> getNavRailDestinations(BuildContext context) {
  final List<NavigationDestination> appBarDestinations = getAppBarDestinations(
    context,
  );
  return appBarDestinations
      .map(
        (destination) => NavigationRailDestination(
          icon: Tooltip(message: destination.label, child: destination.icon),
          selectedIcon: Tooltip(
            message: destination.label,
            child: destination.selectedIcon,
          ),
          label: Text(destination.label),
        ),
      )
      .toList();
}
