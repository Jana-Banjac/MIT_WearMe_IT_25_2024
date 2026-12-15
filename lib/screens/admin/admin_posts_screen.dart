import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/models/comment_model.dart';
import 'package:wearme/models/post_model.dart';
import 'package:wearme/models/review_model.dart';
import 'package:wearme/providers/posts_provider.dart';
import 'package:wearme/providers/reviews_provider.dart';
import 'package:wearme/services/my_app_functions.dart';
import 'package:wearme/widgets/admin/dashboard_btn.dart';

class AdminPostsScreen extends StatelessWidget {
  const AdminPostsScreen({super.key});

  static const routeName = '/AdminPostsScreen';

  @override
  Widget build(BuildContext context) {
    final argument = ModalRoute.of(context)?.settings.arguments;
    final initialIndex = argument is int && argument == 1 ? 1 : 0;
    return AdminAccessGuard(
      child: DefaultTabController(
        length: 2,
        initialIndex: initialIndex,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Content moderation'),
            bottom: const TabBar(
              tabs: [
                Tab(text: 'Posts & comments'),
                Tab(text: 'Reviews'),
              ],
            ),
          ),
          body: const TabBarView(
            children: [
              _PostsTab(),
              _ReviewsTab(),
            ],
          ),
        ),
      ),
    );
  }
}

class _PostsTab extends StatelessWidget {
  const _PostsTab();

  @override
  Widget build(BuildContext context) => StreamBuilder<List<PostModel>>(
        stream: context.read<PostsProvider>().allPostsStream,
        builder: (context, postsSnapshot) {
          if (postsSnapshot.hasError) {
            return Center(
              child: Text('Unable to load posts: ${postsSnapshot.error}'),
            );
          }
          if (!postsSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (postsSnapshot.data!.isEmpty) {
            return const Center(child: Text('No posts found.'));
          }
          return StreamBuilder<List<CommentModel>>(
            stream: context.read<PostsProvider>().allCommentsStream,
            builder: (context, commentsSnapshot) {
              if (commentsSnapshot.hasError) {
                return Center(
                  child:
                      Text('Unable to load comments: ${commentsSnapshot.error}'),
                );
              }
              final comments = commentsSnapshot.data ?? const <CommentModel>[];
              return ListView.builder(
                itemCount: postsSnapshot.data!.length,
                itemBuilder: (context, index) {
                  final post = postsSnapshot.data![index];
                  final postComments = comments
                      .where((comment) => comment.postId == post.postId)
                      .toList();
                  return Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ExpansionTile(
                      title: Text(post.userName),
                      subtitle: Text(
                        post.text.isEmpty ? 'Image post' : post.text,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: IconButton(
                        tooltip: 'Delete post',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _confirmDelete(
                          context,
                          'Delete this post and its comments?',
                          () => context
                              .read<PostsProvider>()
                              .adminDeletePost(post.postId),
                        ),
                      ),
                      children: [
                        if (post.imageUrl.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Image.network(
                              post.imageUrl,
                              height: 150,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.broken_image_outlined,
                              ),
                            ),
                          ),
                        if (postComments.isEmpty)
                          const ListTile(title: Text('No comments'))
                        else
                          ...postComments.map(
                            (comment) => ListTile(
                              dense: true,
                              title: Text(comment.userName),
                              subtitle: Text(comment.text),
                              trailing: IconButton(
                                tooltip: 'Delete comment',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _confirmDelete(
                                  context,
                                  'Delete this comment?',
                                  () => context
                                      .read<PostsProvider>()
                                      .adminDeleteComment(comment.commentId),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      );
}

class _ReviewsTab extends StatelessWidget {
  const _ReviewsTab();

  @override
  Widget build(BuildContext context) => StreamBuilder<List<ReviewModel>>(
        stream: context.read<ReviewsProvider>().allReviewsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Unable to load reviews: ${snapshot.error}'),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.data!.isEmpty) {
            return const Center(child: Text('No reviews found.'));
          }
          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final review = snapshot.data![index];
              return ListTile(
                title: Text('${review.userName} · ${review.rating}/5'),
                subtitle: Text(
                  '${review.comment}\nProduct: ${review.productId}',
                ),
                isThreeLine: true,
                trailing: IconButton(
                  tooltip: 'Delete review',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _confirmDelete(
                    context,
                    'Delete this review?',
                    () => context
                        .read<ReviewsProvider>()
                        .adminDeleteReview(review.reviewId),
                  ),
                ),
              );
            },
          );
        },
      );
}

Future<void> _confirmDelete(
  BuildContext context,
  String prompt,
  Future<void> Function() delete,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Confirm deletion'),
      content: Text(prompt),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    ),
  );
  try {
    await delete();
  } on FirebaseException catch (error) {
    if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
    if (!context.mounted) return;
    await MyAppFunctions.showErrorOrWarningDialog(
      context: context,
      subtitle: error.message ?? error.code,
      fct: () {},
    );
    return;
  } catch (error) {
    if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
    if (!context.mounted) return;
    await MyAppFunctions.showErrorOrWarningDialog(
      context: context,
      subtitle: 'Unable to delete content: $error',
      fct: () {},
    );
    return;
  }
  if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
}
