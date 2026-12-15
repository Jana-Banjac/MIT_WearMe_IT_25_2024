import 'dart:typed_data';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:wearme/consts/validator.dart';
import 'package:wearme/models/post_model.dart';
import 'package:wearme/providers/posts_provider.dart';
import 'package:wearme/services/my_app_functions.dart';
import 'package:wearme/services/storage_service.dart';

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
  final _picker = ImagePicker();
  PostModel? _post;
  XFile? _pickedImage;
  Uint8List? _pickedBytes;
  bool _removeImage = false;
  bool _isPicking = false;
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
    final hasImage = _pickedBytes != null ||
        (!_removeImage && (_urlController.text.isNotEmpty));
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
            if (_pickedBytes != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  _pickedBytes!,
                  height: 220,
                  fit: BoxFit.cover,
                ),
              )
            else if (!_removeImage && _urlController.text.isNotEmpty)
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
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _isPicking ? null : _showImagePicker,
                  icon: _isPicking
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.photo_library_outlined),
                  label: const Text('Camera / gallery'),
                ),
                if (hasImage)
                  TextButton.icon(
                    onPressed: () => setState(() {
                      _pickedImage = null;
                      _pickedBytes = null;
                      _urlController.clear();
                      _removeImage = true;
                    }),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Remove image'),
                  ),
              ],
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

  Future<void> _showImagePicker() async {
    await MyAppFunctions.imagePickerDialog(
      context: context,
      cameraFCT: () => _pickImage(ImageSource.camera),
      galleryFCT: () => _pickImage(ImageSource.gallery),
      removeFCT: () {
        setState(() {
          _pickedImage = null;
          _pickedBytes = null;
          _urlController.clear();
          _removeImage = true;
        });
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    setState(() => _isPicking = true);
    try {
      final image = await _picker.pickImage(source: source, imageQuality: 85);
      if (!mounted || image == null) return;
      final bytes = await image.readAsBytes();
      if (!mounted) return;
      setState(() {
        _pickedImage = image;
        _pickedBytes = bytes;
        _urlController.clear();
        _removeImage = false;
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle: error.message ?? 'Unable to select an image.',
        fct: () {},
      );
    } catch (error) {
      if (!mounted) return;
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle: 'Unable to select an image: $error',
        fct: () {},
      );
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final imageUrl = _urlController.text.trim();
      final selectedImage = imageUrl.isEmpty ? _pickedImage : null;
      if (_post == null) {
        await context.read<PostsProvider>().addPost(
              text: _textController.text,
              image: selectedImage,
              imageUrl: imageUrl.isEmpty ? null : imageUrl,
            );
      } else {
        await context.read<PostsProvider>().updatePost(
              postId: _post!.postId,
              text: _textController.text,
              image: selectedImage,
              imageUrl: imageUrl.isEmpty ? null : imageUrl,
              removeImage: _removeImage,
            );
      }
      if (!mounted) return;
      Navigator.pop(context);
    } on StorageUnavailableException catch (error) {
      if (!mounted) return;
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle: error.message,
        fct: () {},
      );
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
