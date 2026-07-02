import 'package:chromadice/features/menu/home_menu.dart';
import 'package:chromadice/features/menu/loading_screen.dart';
import 'package:flutter/material.dart';

/// Shows the loading animation on launch, then the main menu.
class RootFlow extends StatefulWidget {
  /// Creates the root flow.
  const RootFlow({super.key});

  @override
  State<RootFlow> createState() => _RootFlowState();
}

class _RootFlowState extends State<RootFlow> {
  bool _ready = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: _ready
          ? const HomeMenu(key: ValueKey('menu'))
          : LoadingScreen(
              key: const ValueKey('loading'),
              onDone: () => setState(() => _ready = true),
            ),
    );
  }
}
