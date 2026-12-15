import 'package:flutter/material.dart';
import 'package:wearme/models/review_model.dart';

class ReviewWidget extends StatelessWidget {
  const ReviewWidget({
    super.key,
    required this.review,
    required this.isOwnReview,
    required this.onEdit,
    required this.onDelete,
  });

  final ReviewModel review;
  final bool isOwnReview;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Row(
        children: [
          Expanded(
            child: Text(
              review.userName,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          if (isOwnReview)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'delete') onDelete();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(
              5,
              (index) => Icon(
                index < review.rating ? Icons.star : Icons.star_border,
                size: 18,
                color: Colors.amber.shade700,
              ),
            ),
          ),
          if (review.comment.isNotEmpty) Text(review.comment),
        ],
      ),
    );
  }
}
