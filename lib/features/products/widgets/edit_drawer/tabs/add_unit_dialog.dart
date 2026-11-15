import 'package:flutter/material.dart';
import 'package:pos_system/models/unit_option.dart';

class AddUnitDialog extends StatefulWidget {
  final String baseUnit;
  final ValueChanged<UnitOption> onAdd;

  const AddUnitDialog({super.key, required this.baseUnit, required this.onAdd});

  @override
  State<AddUnitDialog> createState() => _AddUnitDialogState();
}

class _AddUnitDialogState extends State<AddUnitDialog> {
  final _nameCtrl = TextEditingController(text: 'box');
  final _qtyCtrl = TextEditingController(text: '100');
  final _retailCtrl = TextEditingController(text: '45.00');
  final _contractorCtrl = TextEditingController(text: '38.00');
  final _barcodeCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    _retailCtrl.dispose();
    _contractorCtrl.dispose();
    _barcodeCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameCtrl.text.trim();
    final qty = double.tryParse(_qtyCtrl.text.trim()) ?? 1.0;
    final retail = double.tryParse(_retailCtrl.text.trim()) ?? 0.0;
    final contractor = double.tryParse(_contractorCtrl.text.trim()) ?? 0.0;
    final barcode = _barcodeCtrl.text.trim().isNotEmpty ? _barcodeCtrl.text.trim() : null;

    if (name.isEmpty) return;

    widget.onAdd(
      UnitOption(
        name: name,
        qtyInBaseUnit: qty,
        retailPrice: retail,
        contractorPrice: contractor,
        barcode: barcode,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Packaging Unit'),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Unit Name (e.g. box, carton, pack)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _qtyCtrl,
              decoration: InputDecoration(
                labelText: 'Quantity in Base Units',
                suffixText: widget.baseUnit,
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _retailCtrl,
                    decoration: const InputDecoration(labelText: 'Retail Price (\$)'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _contractorCtrl,
                    decoration: const InputDecoration(labelText: 'Contractor Price (\$)'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _barcodeCtrl,
              decoration: const InputDecoration(labelText: 'Unit Barcode (optional)'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ElevatedButton(onPressed: _submit, child: const Text('Add Unit')),
      ],
    );
  }
}
