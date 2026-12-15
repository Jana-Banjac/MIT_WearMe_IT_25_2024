import 'package:flutter/material.dart';
import 'package:wearme/models/order_model.dart';

class StatusChipWidget extends StatelessWidget {
  const StatusChipWidget(this.status, {super.key});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) => Chip(
        label: Text(status.label),
        backgroundColor: status.color.withOpacity(0.14),
        side: BorderSide(color: status.color.withOpacity(0.6)),
        labelStyle: TextStyle(
          color: status.color,
          fontWeight: FontWeight.w600,
        ),
        visualDensity: VisualDensity.compact,
      );
}
