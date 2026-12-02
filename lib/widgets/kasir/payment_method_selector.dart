import 'package:flutter/material.dart';

import '../../models/transaction_model.dart';

class PaymentMethodSelector extends StatelessWidget {
  final PaymentMethod value;
  final ValueChanged<PaymentMethod> onChanged;

  const PaymentMethodSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<PaymentMethod>(
        showSelectedIcon: false,
        segments: [
          for (final method in PaymentMethod.values)
            ButtonSegment<PaymentMethod>(
              value: method,
              icon: Icon(method.icon),
              label: Text(method.label),
            ),
        ],
        selected: {value},
        onSelectionChanged: (selection) => onChanged(selection.first),
      ),
    );
  }
}