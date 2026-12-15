import 'package:flutter/material.dart';

class RatingBar extends StatelessWidget {
  const RatingBar({
    super.key,
    required this.rating,
    this.onChanged,
    this.size = 22,
  });

  final double rating;
  final ValueChanged<int>? onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final value = index + 1;
        final icon = rating >= value
            ? Icons.star
            : rating >= value - 0.5
                ? Icons.star_half
                : Icons.star_border;
        return InkWell(
          onTap: onChanged == null ? null : () => onChanged!(value),
          child: Icon(
            icon,
            size: size,
            color: Colors.amber.shade700,
          ),
        );
      }),
    );
  }
}
