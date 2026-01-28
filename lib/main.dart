import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:media_kit/media_kit.dart';

import 'app/screens/main/main_screen.dart';
import 'app/theme/theme.dart';
import 'core/provider/theme_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Necessary initialization for package:media_kit.
  // Wrap initialization to avoid crashing when native libraries are missing
  // (e.g. running on an x86 emulator that doesn't have libmpv).
  try {
    MediaKit.ensureInitialized();
  } catch (e, st) {
    // Log the error and continue so the app can run for UI/debugging.
    // The real fix is to run on a device/AVD that includes the native libs
    // or to add the appropriate `libmpv.so` for the target ABI.
    debugPrint('media_kit: ensureInitialized failed: $e');
    debugPrintStack(stackTrace: st);
  }

  runApp(
    // For widgets to be able to read providers, we need to wrap the entire
    // application in a "ProviderScope" widget.
    // This is where the state of our providers will be stored.
    ProviderScope(
      child: RestartWidget(
        child: const MyApp(), // Added const
      ),
    ),
  );
}

class RestartWidget extends StatefulWidget {
  const RestartWidget({super.key, required this.child});

  final Widget child;

  static void restartApp(BuildContext context) {
    context.findAncestorStateOfType<_RestartWidgetState>()?.restartApp();
  }

  @override
  State<RestartWidget> createState() => _RestartWidgetState();
}

class _RestartWidgetState extends State<RestartWidget> {
  Key key = UniqueKey();

  void restartApp() {
    setState(() {
      key = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: key,
      child: widget.child,
    );
  }
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeProvider);

    return MaterialApp(
      title: '视频听写',
      debugShowCheckedModeBanner: false,
      themeMode: themeState.themeMode,
      theme: m3LightThemeData(context, themeState.colorSeed.color),
      darkTheme: m3DarkThemeData(context, themeState.colorSeed.color),
      home: const MainScreen(),
      builder: EasyLoading.init(),
    );
  }
}
