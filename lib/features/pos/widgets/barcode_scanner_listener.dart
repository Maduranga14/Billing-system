import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/repository_providers.dart';
import '../providers/pos_providers.dart';

class BarcodeScannerListener extends ConsumerStatefulWidget {
  final Widget child;

  const BarcodeScannerListener({
    super.key,
    required this.child,
  });

  @override
  ConsumerState<BarcodeScannerListener> createState() => _BarcodeScannerListenerState();
}

class _BarcodeScannerListenerState extends ConsumerState<BarcodeScannerListener> {
  final StringBuffer _buffer = StringBuffer();
  DateTime _lastKeyPressTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    super.dispose();
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return false;

    final now = DateTime.now();
    final elapsed = now.difference(_lastKeyPressTime).inMilliseconds;
    _lastKeyPressTime = now;

    // Barcode scanners type very rapidly (< 60ms between characters)
    if (event.logicalKey == LogicalKeyboardKey.enter) {
      if (_buffer.length >= 3) {
        final code = _buffer.toString();
        _buffer.clear();
        _processScannedBarcode(code);
        return true;
      }
      _buffer.clear();
      return false;
    }

    final char = event.character;
    if (char != null && char.isNotEmpty) {
      if (elapsed > 100 && _buffer.isNotEmpty) {
        _buffer.clear(); // Reset if typed manually with long pause
      }
      _buffer.write(char);
    }

    return false;
  }

  Future<void> _processScannedBarcode(String barcode) async {
    final repo = ref.read(productRepositoryProvider);
    final product = await repo.getProductByBarcode(barcode);

    if (!mounted) return;

    if (product != null) {
      final matchingVariant = product.variants.firstWhere(
        (v) => v.barcode == barcode || v.unitOptions.any((u) => u.barcode == barcode),
        orElse: () => product.defaultVariant,
      );
      final matchingUnit = matchingVariant.unitOptions.firstWhere(
        (u) => u.barcode == barcode,
        orElse: () => matchingVariant.defaultUnit,
      );
      final customer = ref.read(selectedCustomerProvider);
      ref.read(cartProvider.notifier).addProduct(
            product,
            variant: matchingVariant,
            unit: matchingUnit,
            customer: customer,
          );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text('Scanned & added: ${product.name} (${matchingVariant.name})'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text('Barcode not found: $barcode'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
