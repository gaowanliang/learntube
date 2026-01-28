import 'package:flutter/material.dart';

enum ScreenSelected {
  dictation(0),
  mediaList(1),
  vocabulary(2),
  setting(3);

  const ScreenSelected(this.value);
  final int value;
}

// NavigationRail shows if the screen width is greater or equal to
// narrowScreenWidthThreshold; otherwise, NavigationBar is used for navigation.
const double narrowScreenWidthThreshold = 450;

const double mediumWidthBreakpoint = 1000;
const double largeWidthBreakpoint = 1500;

const double transitionLength = 500;

List<NavigationDestination> getAppBarDestinations(BuildContext context) {
  return [
    NavigationDestination(
      tooltip: '',
      icon: Icon(Icons.keyboard_voice_outlined),
      label: '听写',
      selectedIcon: Icon(Icons.keyboard_voice),
    ),
    NavigationDestination(
      tooltip: '',
      icon: Icon(Icons.list_alt_outlined),
      label: '列表',
      selectedIcon: Icon(Icons.list_alt),
    ),
    NavigationDestination(
      tooltip: '',
      icon: Icon(Icons.book_outlined),
      label: '生词本',
      selectedIcon: Icon(Icons.book),
    ),
    NavigationDestination(
      tooltip: '',
      icon: Icon(Icons.settings_outlined),
      label: '设置',
      selectedIcon: Icon(Icons.settings),
    ),
  ];
}
