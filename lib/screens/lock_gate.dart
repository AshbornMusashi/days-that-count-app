import 'package:flutter/material.dart';
import 'pin_screen.dart';

class LockGate extends StatefulWidget {
  final Widget child;

  const LockGate({super.key, required this.child});

  @override
  State<LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<LockGate> {
  bool _unlocked = false;

  @override
  Widget build(BuildContext context) {
    if (_unlocked) return widget.child;

    return PinScreen(
      onUnlocked: () => setState(() => _unlocked = true),
    );
  }
}
