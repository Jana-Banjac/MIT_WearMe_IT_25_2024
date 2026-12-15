import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:wearme/consts/validator.dart';
import 'package:wearme/models/user_model.dart';
import 'package:wearme/providers/user_provider.dart';
import 'package:wearme/screens/auth/login.dart';
import 'package:wearme/screens/root_screen.dart';
import 'package:wearme/services/my_app_functions.dart';
import 'package:wearme/services/storage_service.dart';
import 'package:wearme/widgets/auth/image_picker_widget.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  static const routeName = '/RegisterScreen';

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _repeatPasswordController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _repeatPasswordFocus = FocusNode();
  final _imagePicker = ImagePicker();
  XFile? _pickedImage;
  bool _isLoading = false;
  bool _isPickingImage = false;
  bool _obscurePassword = true;
  bool _obscureRepeatPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _repeatPasswordController.dispose();
    _imageUrlController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _repeatPasswordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              PickImageWidget(
                pickedImage: _pickedImage,
                imageUrl: _imageUrlController.text.trim().isEmpty
                    ? null
                    : _imageUrlController.text.trim(),
                isLoading: _isPickingImage,
                onEdit: _showImagePicker,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _imageUrlController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Avatar image URL (optional)',
                  hintText: 'https://...',
                ),
                validator: MyValidators.imageUrlValidator,
                onChanged: (value) {
                  setState(() {
                    if (value.trim().isNotEmpty) _pickedImage = null;
                  });
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                focusNode: _nameFocus,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                decoration: const InputDecoration(labelText: 'Name'),
                validator: MyValidators.displayNamevalidator,
                onFieldSubmitted: (_) =>
                    FocusScope.of(context).requestFocus(_emailFocus),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                focusNode: _emailFocus,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(labelText: 'Email'),
                validator: MyValidators.emailValidator,
                onFieldSubmitted: (_) =>
                    FocusScope.of(context).requestFocus(_passwordFocus),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordController,
                focusNode: _passwordFocus,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                decoration: InputDecoration(
                  labelText: 'Password',
                  suffixIcon: IconButton(
                    onPressed: () => setState(
                      () => _obscurePassword = !_obscurePassword,
                    ),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                  ),
                ),
                validator: MyValidators.passwordValidator,
                onFieldSubmitted: (_) =>
                    FocusScope.of(context).requestFocus(_repeatPasswordFocus),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _repeatPasswordController,
                focusNode: _repeatPasswordFocus,
                obscureText: _obscureRepeatPassword,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: 'Repeat password',
                  suffixIcon: IconButton(
                    onPressed: () => setState(
                      () => _obscureRepeatPassword = !_obscureRepeatPassword,
                    ),
                    icon: Icon(
                      _obscureRepeatPassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                  ),
                ),
                validator: (value) => MyValidators.repeatPasswordValidator(
                  value,
                  _passwordController.text,
                ),
                onFieldSubmitted: (_) => _register(),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _isLoading || _isPickingImage ? null : _register,
                child: _isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Create account'),
              ),
              TextButton(
                onPressed: _isLoading
                    ? null
                    : () => Navigator.pushReplacementNamed(
                          context,
                          LoginScreen.routeName,
                        ),
                child: const Text('Already have an account? Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showImagePicker() async {
    await MyAppFunctions.imagePickerDialog(
      context: context,
      cameraFCT: () => _pickImage(ImageSource.camera),
      galleryFCT: () => _pickImage(ImageSource.gallery),
      removeFCT: () => setState(() {
        _pickedImage = null;
        _imageUrlController.clear();
      }),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    setState(() => _isPickingImage = true);
    try {
      final image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (!mounted) return;
      if (image != null) {
        setState(() {
          _pickedImage = image;
          _imageUrlController.clear();
        });
      }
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
      if (mounted) setState(() => _isPickingImage = false);
    }
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final pickedImage = _pickedImage;
    final avatarImageUrl = _imageUrlController.text.trim();
    setState(() => _isLoading = true);
    try {
      final credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw StateError('Firebase did not return the created user.');
      }

      var imageUrl = avatarImageUrl;
      var imageUploadFailed = false;
      if (pickedImage != null && avatarImageUrl.isEmpty) {
        try {
          imageUrl = await StorageService.uploadFile(
            file: pickedImage,
            path: 'userImages/${user.uid}.jpg',
          );
        } on StorageUnavailableException {
          imageUploadFailed = true;
        }
      }

      final userModel = UserModel(
        userId: user.uid,
        userName: name,
        userImage: imageUrl,
        userEmail: email,
        createdAt: Timestamp.now(),
        userCart: const [],
        userWish: const [],
        userRole: 'user',
        userAddress: '',
      );
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set(userModel.toMap());
      } catch (error) {
        try {
          await user.delete();
        } catch (cleanupError) {
          throw StateError(
            'Could not create the user profile ($error), and Firebase Auth '
            'cleanup also failed ($cleanupError).',
          );
        }
        rethrow;
      }
      if (!mounted) return;

      await context.read<UserProvider>().fetchUserInfo();
      if (!mounted) return;
      await Fluttertoast.showToast(
        msg: imageUploadFailed
            ? 'Account created, but the photo could not be uploaded'
            : 'An account has been created',
      );
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        RootScreen.routeName,
        (route) => false,
      );
    } on FirebaseAuthException catch (error) {
      final message = '${error.code}: ${error.message}';
      debugPrint(message);
      if (!mounted) return;
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle: message,
        fct: () {},
      );
    } on FirebaseException catch (error) {
      final message = '${error.code}: ${error.message}';
      debugPrint(message);
      if (!mounted) return;
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle: message,
        fct: () {},
      );
    } catch (error) {
      final message = error.toString();
      debugPrint(message);
      if (!mounted) return;
      await MyAppFunctions.showErrorOrWarningDialog(
        context: context,
        subtitle: message,
        fct: () {},
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
