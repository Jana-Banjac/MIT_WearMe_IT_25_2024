import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:wearme/consts/validator.dart';
import 'package:wearme/models/user_model.dart';
import 'package:wearme/providers/user_provider.dart';
import 'package:wearme/screens/auth/login.dart';
import 'package:wearme/screens/inner_screen/orders/orders_screen.dart';
import 'package:wearme/screens/inner_screen/posts/posts_screen.dart';
import 'package:wearme/screens/inner_screen/view_recently.dart';
import 'package:wearme/screens/inner_screen/wishlist.dart';
import 'package:wearme/services/dev_seed_service.dart';
import 'package:wearme/services/my_app_functions.dart';
import 'package:wearme/widgets/auth/image_picker_widget.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  static const routeName = '/ProfileScreen';

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with AutomaticKeepAliveClientMixin<ProfileScreen> {
  @override
  bool get wantKeepAlive => true;
  bool _isLoggingOut = false;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final userProvider = context.watch<UserProvider>();
    final user = userProvider.getUserModel;
    final isLoggedIn = userProvider.isLoggedIn;

    if (userProvider.isLoading && user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (isLoggedIn && user != null)
            _UserHeader(user: user)
          else
            const _GuestBanner(),
          if (userProvider.error != null) ...[
            const SizedBox(height: 12),
            Text(
              'Unable to load your profile: ${userProvider.error}',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            TextButton(
              onPressed: userProvider.fetchUserInfo,
              child: const Text('Retry'),
            ),
          ],
          const SizedBox(height: 20),
          const _SectionHeader(title: 'General'),
          if (isLoggedIn) ...[
            CustomListTile(
              icon: Icons.receipt_long_outlined,
              text: 'All Orders',
              function: () => _openGuarded(context, OrdersScreen.routeName),
            ),
            CustomListTile(
              icon: Icons.dynamic_feed_outlined,
              text: 'My posts',
              function: () => _openGuarded(
                context,
                PostsScreen.routeName,
                arguments: true,
              ),
            ),
            CustomListTile(
              icon: Icons.favorite_border,
              text: 'Wishlist',
              function: () => _openGuarded(context, WishlistScreen.routeName),
            ),
          ],
          CustomListTile(
            icon: Icons.history,
            text: 'View recently',
            function: () => Navigator.pushNamed(
              context,
              ViewedRecentlyScreen.routeName,
            ),
          ),
          if (isLoggedIn)
            CustomListTile(
              icon: Icons.location_on_outlined,
              text: 'Address',
              function: user == null
                  ? userProvider.fetchUserInfo
                  : () => _showAddress(context, user),
            ),
          const SizedBox(height: 16),
          const _SectionHeader(title: 'Settings'),
          if (isLoggedIn)
            CustomListTile(
              icon: Icons.edit_outlined,
              text: 'Edit profile',
              function: user == null
                  ? userProvider.fetchUserInfo
                  : () => _editProfile(context, user),
            ),
          if (kDebugMode && isLoggedIn) ...[
            // TEMPORARY – to be removed
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.cloud_upload_outlined),
              title: const Text('Seed sample products (dev)'),
              onTap: () => DevSeedService.seedProducts(context: context),
            ),
          ],
          const SizedBox(height: 20),
          if (isLoggedIn)
            FilledButton.icon(
              onPressed: _isLoggingOut ? null : _confirmLogout,
              icon: const Icon(Icons.logout),
              label: _isLoggingOut
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Logout'),
            )
          else
            FilledButton.icon(
              onPressed: () => Navigator.pushNamed(
                context,
                LoginScreen.routeName,
              ),
              icon: const Icon(Icons.login),
              label: const Text('Login'),
            ),
        ],
      ),
    );
  }

  void _openGuarded(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    if (!MyAppFunctions.requireLogin(context: context)) return;
    Navigator.pushNamed(context, routeName, arguments: arguments);
  }

  void _showAddress(BuildContext context, UserModel? user) {
    if (!MyAppFunctions.requireLogin(context: context)) return;
    showDialog<void>(
      context: context,
      builder: (_) => _AddressDialog(address: user?.userAddress ?? ''),
    );
  }

  void _editProfile(BuildContext context, UserModel user) {
    showDialog<void>(
      context: context,
      builder: (_) => _EditProfileDialog(user: user),
    );
  }

  void _confirmLogout() {
    MyAppFunctions.showErrorOrWarningDialog(
      context: context,
      subtitle: 'Are you sure you want to log out?',
      isError: false,
      fct: _logout,
    );
  }

  Future<void> _logout() async {
    setState(() => _isLoggingOut = true);
    try {
      await FirebaseAuth.instance.signOut();
      if (!mounted) return;
      context.read<UserProvider>().clear();
      Navigator.pushNamedAndRemoveUntil(
        context,
        LoginScreen.routeName,
        (route) => false,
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
        subtitle: 'Unable to log out: $error',
        fct: () {},
      );
    } finally {
      if (mounted) setState(() => _isLoggingOut = false);
    }
  }
}

class _AddressDialog extends StatefulWidget {
  const _AddressDialog({required this.address});

  final String address;

  @override
  State<_AddressDialog> createState() => _AddressDialogState();
}

class _AddressDialogState extends State<_AddressDialog> {
  late final TextEditingController _controller;
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.address);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Delivery address'),
        content: Form(
          key: _formKey,
          child: TextFormField(
            controller: _controller,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Address',
              border: OutlineInputBorder(),
            ),
            validator: MyValidators.addressValidator,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ],
      );

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      await context.read<UserProvider>().updateUserAddress(_controller.text);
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

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({required this.user});

  final UserModel user;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _imageUrlController;
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();
  XFile? _pickedImage;
  bool _removeImage = false;
  bool _isSaving = false;
  bool _isPicking = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.userName);
    _imageUrlController = TextEditingController(text: widget.user.userImage);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit profile'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PickImageWidget(
                pickedImage: _pickedImage,
                imageUrl: _removeImage || _imageUrlController.text.isEmpty
                    ? null
                    : _imageUrlController.text,
                isLoading: _isPicking,
                onEdit: _showImagePicker,
              ),
              const SizedBox(height: 16),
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
                    if (value.trim().isNotEmpty) {
                      _pickedImage = null;
                      _removeImage = false;
                    }
                  });
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: MyValidators.displayNamevalidator,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save'),
        ),
      ],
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
        _removeImage = true;
      }),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    setState(() => _isPicking = true);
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
          _removeImage = false;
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
      if (mounted) setState(() => _isPicking = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final imageUrl = _imageUrlController.text.trim();
      await context.read<UserProvider>().updateUserInfo(
            name: _nameController.text,
            imageFile: imageUrl.isEmpty ? _pickedImage : null,
            imageUrl: imageUrl.isEmpty ? null : imageUrl,
            removeImage: _removeImage,
          );
      if (!mounted) return;
      final uploadWarning = context.read<UserProvider>().imageUploadWarning;
      if (uploadWarning != null) {
        await MyAppFunctions.showErrorOrWarningDialog(
          context: context,
          subtitle: uploadWarning,
          isError: false,
          fct: () => Navigator.pop(context),
        );
        return;
      }
      await Fluttertoast.showToast(msg: 'Profile updated');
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
        subtitle: 'Unable to update profile: $error',
        fct: () {},
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}

class _UserHeader extends StatelessWidget {
  const _UserHeader({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final image = user.userImage;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 32,
              child: image.isEmpty
                  ? const Icon(Icons.person_outline, size: 36)
                  : ClipOval(
                      child: Image.network(
                        image,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.person_outline, size: 36),
                      ),
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.userName,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(user.userEmail),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuestBanner extends StatelessWidget {
  const _GuestBanner();

  @override
  Widget build(BuildContext context) => const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 32,
                child: Icon(Icons.person_outline, size: 36),
              ),
              SizedBox(width: 14),
              Expanded(
                child: Text('Please login to have unlimited access'),
              ),
            ],
          ),
        ),
      );
}

class CustomListTile extends StatelessWidget {
  const CustomListTile({
    super.key,
    this.imagePath,
    this.icon,
    required this.text,
    required this.function,
  }) : assert(imagePath != null || icon != null);

  final String? imagePath;
  final IconData? icon;
  final String text;
  final VoidCallback function;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: icon != null
          ? Icon(icon, size: 34)
          : Image.asset(imagePath!, height: 34),
      title: Text(text),
      trailing: const Icon(Icons.chevron_right),
      onTap: function,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          title,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      );
}
