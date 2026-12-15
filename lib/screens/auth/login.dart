import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/consts/validator.dart';
import 'package:wearme/providers/user_provider.dart';
import 'package:wearme/screens/auth/forgot_password.dart';
import 'package:wearme/screens/auth/register.dart';
import 'package:wearme/screens/root_screen.dart';
import 'package:wearme/services/assets_manager.dart';
import 'package:wearme/services/my_app_functions.dart';
import 'package:wearme/widgets/auth/google_btn.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static const routeName = '/LoginScreen';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final argument = ModalRoute.of(context)?.settings.arguments;
    if (argument is String && _emailController.text.isEmpty) {
      _emailController.text = argument;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset(
                    AssetsManager.logo,
                    height: 72,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.shopping_bag_outlined, size: 64),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Welcome to WearMe',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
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
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    decoration: InputDecoration(
                      labelText: 'Password',
                      suffixIcon: IconButton(
                        tooltip: _obscurePassword
                            ? 'Show password'
                            : 'Hide password',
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
                    onFieldSubmitted: (_) => _login(),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _isLoading
                          ? null
                          : () => Navigator.pushNamed(
                                context,
                                ForgotPasswordScreen.routeName,
                                arguments: _emailController.text,
                              ),
                      child: const Text('Forgot password?'),
                    ),
                  ),
                  FilledButton(
                    onPressed: _isLoading ? null : _login,
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Login'),
                  ),
                  const SizedBox(height: 12),
                  const GoogleBtnWidget(),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: _isLoading
                        ? null
                        : () => Navigator.pushNamed(
                              context,
                              RegisterScreen.routeName,
                            ),
                    child: const Text('Sign up'),
                  ),
                  TextButton(
                    onPressed: _isLoading
                        ? null
                        : () => Navigator.pushNamedAndRemoveUntil(
                              context,
                              RootScreen.routeName,
                              (route) => false,
                            ),
                    child: const Text('Continue as guest'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;

      final userProvider = context.read<UserProvider>();
      await userProvider.fetchUserInfo();
      if (!mounted) return;
      if (userProvider.isBlocked) {
        await FirebaseAuth.instance.signOut();
        if (!mounted) return;
        userProvider.clear();
        await MyAppFunctions.showBlockedAccountDialog(context: context);
        return;
      }
      if (userProvider.error != null) {
        await MyAppFunctions.showErrorOrWarningDialog(
          context: context,
          subtitle: userProvider.error!,
          fct: () {},
        );
        if (!mounted) return;
      }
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
