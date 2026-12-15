import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/consts/validator.dart';
import 'package:wearme/models/post_model.dart';
import 'package:wearme/providers/posts_provider.dart';
import 'package:wearme/services/my_app_functions.dart';

class AddEditPostScreen extends StatefulWidget {
  const AddEditPostScreen({super.key});

  static const routeName = '/AddEditPostScreen';

  @override
  State<AddEditPostScreen> createState() => _AddEditPostScreenState();
}

class _AddEditPostScreenState extends State<AddEditPostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _textController = TextEditingController();
  final _urlController = TextEditingController();
  PostModel? _post;
  bool _isSaving = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final argument = ModalRoute.of(context)?.settings.arguments;
    if (argument is PostModel) {
      _post = argument;
      _textController.text = argument.text;
      _urlController.text = argument.imageUrl;
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = _urlController.text.trim().isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: Text(_post == null ? 'New post' : 'Edit post')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _textController,
              minLines: 3,
              maxLines: 7,
              decoration: const InputDecoration(
                labelText: 'What would you like to share?',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if ((value == null || value.trim().isEmpty) && !hasImage) {
                  return 'Add some text or an image';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            if (hasImage)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  _urlController.text,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox(
                    height: 120,
                    child: Center(child: Icon(Icons.image_not_supported)),
                  ),
                ),
              ),
            TextFormField(
              controller: _urlController,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Image URL (optional)',
                hintText: 'https://...',
              ),
              validator: MyValidators.imageUrlValidator,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_post == null ? 'Post' : 'Save changes'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final imageUrl = _urlController.text.trim();
      if (_post == null) {
        await context.read<PostsProvider>().addPost(
              text: _textController.text,
              imageUrl: imageUrl.isEmpty ? null : imageUrl,
            );
      } else {
        await context.read<PostsProvider>().updatePost(
              postId: _post!.postId,
              text: _textController.text,
              imageUrl: imageUrl.isEmpty ? null : imageUrl,
            );
      }
      if (!mounted) return;
      Navigator.pop(context);
    } on FirebaseException catch (error) {
      if (!mounted) return;
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle: error.message ?? error.code,
        fct: () {},
      );
    } catch (error) {
      if (!mounted) return;
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle: error.toString(),
        fct: () {},
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}
