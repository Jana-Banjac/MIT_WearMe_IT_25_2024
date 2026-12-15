import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/models/post_model.dart';
import 'package:wearme/providers/posts_provider.dart';
import 'package:wearme/providers/user_provider.dart';
import 'package:wearme/screens/inner_screen/posts/add_edit_post_screen.dart';
import 'package:wearme/services/my_app_functions.dart';
import 'package:wearme/widgets/posts/post_widget.dart';

import 'comments_sheet.dart';

class PostsScreen extends StatelessWidget {
  const PostsScreen({super.key});

  static const routeName = '/PostsScreen';

  @override
  Widget build(BuildContext context) {
    final onlyMine = ModalRoute.of(context)?.settings.arguments == true;
    final currentUserId = context.watch<UserProvider>().getUserModel?.userId;
    return Scaffold(
      appBar: AppBar(title: Text(onlyMine ? 'My posts' : 'Posts')),
      body: StreamBuilder<List<PostModel>>(
        stream: context.read<PostsProvider>().postsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Unable to load posts: ${snapshot.error}'),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final posts = snapshot.data!
              .where((post) => !onlyMine || post.userId == currentUserId)
              .toList();
          if (posts.isEmpty) {
            return Center(
              child: Text(onlyMine ? 'You have not posted yet.' : 'No posts yet.'),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              return StreamBuilder(
                stream: context.read<PostsProvider>().commentsStream(post.postId),
                builder: (context, comments) => PostWidget(
                  post: post,
                  commentCount: comments.data?.length ?? 0,
                  isOwnPost: currentUserId == post.userId,
                  onComments: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => CommentsSheet(postId: post.postId),
                  ),
                  onEdit: () => Navigator.pushNamed(
                    context,
                    AddEditPostScreen.routeName,
                    arguments: post,
                  ),
                  onDelete: () => _deletePost(context, post),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (!MyAppFunctions.requireLogin(context: context)) return;
          Navigator.pushNamed(context, AddEditPostScreen.routeName);
        },
        icon: const Icon(Icons.add),
        label: const Text('New post'),
      ),
    );
  }

  Future<void> _deletePost(BuildContext context, PostModel post) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete post?'),
        content: const Text('The post and its comments will be removed.'),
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
    try {
      await context.read<PostsProvider>().deletePost(post.postId);
    } on FirebaseException catch (error) {
      if (!context.mounted) return;
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle: error.message ?? error.code,
        fct: () {},
      );
    } catch (error) {
      if (!context.mounted) return;
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle: error.toString(),
        fct: () {},
      );
    }
  }
}
