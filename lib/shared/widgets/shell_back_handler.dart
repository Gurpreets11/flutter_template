import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Android back-button behavior for the tab shell:
///  - on a non-home tab: go to the home tab
///  - on the home tab: first press shows [message], a second press within
///    [exitWindow] closes the app
class ShellBackHandler extends StatefulWidget {
  const ShellBackHandler({
    super.key,
    required this.child,
    required this.isHome,
    required this.onGoHome,
    required this.message,
    this.exitWindow = const Duration(seconds: 10),
  });

  final Widget child;
  final bool isHome;
  final VoidCallback onGoHome;
  final String message;

  /// How long after the first back press a second press will exit.
  final Duration exitWindow;

  @override
  State<ShellBackHandler> createState() => _ShellBackHandlerState();
}

class _ShellBackHandlerState extends State<ShellBackHandler> {
  DateTime? _lastBack;

  void _onBack() {
    if (!widget.isHome) {
      widget.onGoHome();
      return;
    }
    final now = DateTime.now();
    final last = _lastBack;
    if (last != null && now.difference(last) <= widget.exitWindow) {
      SystemNavigator.pop();
      return;
    }
    _lastBack = now;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(widget.message),
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          // Sits above the floating nav bar.
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 100),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: widget.child,
    );
  }
}
