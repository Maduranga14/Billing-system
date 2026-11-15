import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Intent for triggering product search (F2)
class SearchIntent extends Intent {
  const SearchIntent();
}

/// Intent for opening customer selector (F4)
class CustomerIntent extends Intent {
  const CustomerIntent();
}

/// Intent for opening checkout payment (F8)
class PayIntent extends Intent {
  const PayIntent();
}

/// Intent for holding the current cart (F9)
class HoldIntent extends Intent {
  const HoldIntent();
}

/// Intent for opening keyboard shortcuts help (F1)
class HelpIntent extends Intent {
  const HelpIntent();
}

/// Map of logical keys to Intents for desktop pos operations
class AppShortcuts {
  static final Map<ShortcutActivator, Intent> shortcuts = {
    const SingleActivator(LogicalKeyboardKey.f1): const HelpIntent(),
    const SingleActivator(LogicalKeyboardKey.f2): const SearchIntent(),
    const SingleActivator(LogicalKeyboardKey.f4): const CustomerIntent(),
    const SingleActivator(LogicalKeyboardKey.f8): const PayIntent(),
    const SingleActivator(LogicalKeyboardKey.f9): const HoldIntent(),
  };
}
