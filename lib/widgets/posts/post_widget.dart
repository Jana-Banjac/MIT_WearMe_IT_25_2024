import 'package:flutter/material.dart';
import 'package:wearme/models/post_model.dart';

class PostWidget extends StatelessWidget {
  const PostWidget({
    super.key,
    required this.post,
    required this.commentCount,
    required this.isOwnPost,
    required this.onComments,
    required this.onEdit,
    required this.onDelete,
  });

  final PostModel post;
  final int commentCount;
  final bool isOwnPost;
  final VoidCallback onComments;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final age = DateTime.now().difference(post.createdAt.toDate());
    final relativeTime = age.inDays >= 1
        ? '${age.inDays}d ago'
        : age.inHours >= 1
            ? '${age.inHours}h ago'
            : age.inMinutes >= 1
                ? '${age.inMinutes}m ago'
                : 'just now';
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  child: post.userImage.isEmpty
                      ? const Icon(Icons.person_outline)
                      : ClipOval(
                          child: Image.network(
                            post.userImage,
                            width: 40,
                            height: 40,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.person_outline),
                          ),
                        ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.userName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        relativeTime,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (isOwnPost)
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
            if (post.text.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(post.text),
            ],
            if (post.imageUrl.isNotEmpty) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  post.imageUrl,
                  width: double.infinity,
                  height: 240,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox(
                    height: 120,
                    child: Center(child: Icon(Icons.image_not_supported)),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: onComments,
              icon: const Icon(Icons.mode_comment_outlined),
              label: Text('$commentCount comments'),
            ),
          ],
        ),
      ),
    );
  }
}
