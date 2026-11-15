import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos_system/core/theme/theme_extensions.dart';
import 'package:pos_system/features/auth/providers/auth_providers.dart';
import 'package:pos_system/features/auth/widgets/login_branding_pane.dart';
import 'package:pos_system/features/auth/widgets/pin_keypad.dart';
import 'package:pos_system/features/auth/widgets/staff_avatar_tile.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  String _enteredPin = '';
  String? _errorMessage;

  void _onDigitPressed(String digit) {
    if (_enteredPin.length < 4) {
      setState(() {
        _errorMessage = null;
        _enteredPin += digit;
      });
      if (_enteredPin.length == 4) {
        _submitPin();
      }
    }
  }

  void _onBackspace() {
    if (_enteredPin.isNotEmpty) {
      setState(() {
        _errorMessage = null;
        _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
      });
    }
  }

  void _onClear() {
    setState(() {
      _errorMessage = null;
      _enteredPin = '';
    });
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final char = event.character;
    if (char != null && RegExp(r'^[0-9]$').hasMatch(char)) {
      _onDigitPressed(char);
      return KeyEventResult.handled;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.backspace) {
      _onBackspace();
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.escape) {
      _onClear();
      return KeyEventResult.handled;
    } else if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.numpadEnter) {
      if (_enteredPin.length == 4) _submitPin();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _submitPin() {
    final selectedUser = ref.read(selectedLoginUserProvider);
    final success = ref.read(currentUserProvider.notifier).loginWithPin(selectedUser, _enteredPin);

    if (success) {
      final shift = ref.read(currentShiftProvider);
      try {
        if (shift == null || !shift.isOpen) {
          context.go('/open-shift');
        } else {
          context.go('/');
        }
      } catch (_) {}
    } else {
      setState(() {
        _errorMessage = 'Invalid PIN for ${selectedUser.name}. Try ${selectedUser.isManager ? "1234" : "0000"}.';
        _enteredPin = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final allUsers = ref.watch(allUsersProvider);
    final selectedUser = ref.watch(selectedLoginUserProvider);

    return Focus(
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        backgroundColor: colors.background,
        body: Row(
          children: [
            // Left Pane (40%): Shop Logo & Welcome Text
            const Expanded(
              flex: 4,
              child: LoginBrandingPane(),
            ),

            // Right Pane (60%): Staff Avatar Tiles & Numeric Keypad
            Expanded(
              flex: 6,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 32),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Select Staff Member',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Tap your profile and enter your 4-digit PIN',
                          style: TextStyle(color: colors.textSecondary, fontSize: 13),
                        ),
                        const SizedBox(height: 24),

                        // Staff Avatar Tiles Row
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (final user in allUsers)
                                StaffAvatarTile(
                                  user: user,
                                  isSelected: user.id == selectedUser.id,
                                  onTap: () {
                                    setState(() {
                                      _errorMessage = null;
                                      _enteredPin = '';
                                    });
                                    ref.read(selectedLoginUserProvider.notifier).selectUser(user);
                                  },
                                ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 28),

                      // PIN Dots Display
                      Text(
                        'PIN for ${selectedUser.name}',
                        style: TextStyle(
                          color: colors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(4, (index) {
                          final isFilled = index < _enteredPin.length;
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isFilled ? colors.primary : colors.inputBackground,
                              border: Border.all(
                                color: isFilled ? colors.primary : colors.borderLight,
                                width: 2,
                              ),
                              boxShadow: isFilled
                                  ? [
                                      BoxShadow(
                                        color: colors.primary.withValues(alpha: 0.4),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                          );
                        }),
                      ),

                      // Error message if any
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: colors.danger.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: colors.danger.withValues(alpha: 0.3)),
                          ),
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(color: colors.danger, fontSize: 12, fontWeight: FontWeight.w600),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),

                      // Large Numeric Keypad (3x4 Grid)
                      PinKeypad(
                        onDigitPressed: _onDigitPressed,
                        onClear: _onClear,
                        onBackspace: _onBackspace,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
}
