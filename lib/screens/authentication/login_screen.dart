import 'package:flutter/material.dart';

import '../../routes/app_routes.dart';
import '../../services/auth/auth_service.dart';
import '../../widgets/premium_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _auth = AuthService();
  bool _remember = true;
  bool _obscure = true;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadRemembered();
  }

  Future<void> _loadRemembered() async {
    _email.text = await _auth.rememberedEmail();
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final result = await _auth.signIn(email: _email.text, password: _password.text, remember: _remember);
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, result.isAdmin ? AppRoutes.admin : AppRoutes.userHome, (_) => false);
    } catch (error) {
      showHarborSnack(context, error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: HarborBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: GlassCard(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const HarborLogo(size: 76),
                        const SizedBox(height: 28),
                        Text('Welcome Back', style: Theme.of(context).textTheme.headlineMedium),
                        Text('Login to continue', style: TextStyle(color: Colors.white.withValues(alpha: .62))),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(labelText: 'Email Address', prefixIcon: Icon(Icons.mail_outline_rounded)),
                          validator: (value) => value != null && value.contains('@') ? null : 'Enter a valid email address',
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _password,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                              onPressed: () => setState(() => _obscure = !_obscure),
                            ),
                          ),
                          validator: (value) => value != null && value.length >= 6 ? null : 'Password must be at least 6 characters',
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Checkbox(
                                    value: _remember,
                                    activeColor: HarborColors.gold,
                                    onChanged: (value) => setState(() => _remember = value ?? true),
                                  ),
                                  const Text('Remember Me'),
                                ],
                              ),
                              TextButton(
                                onPressed: () => Navigator.pushNamed(context, AppRoutes.forgot),
                                child: const Text('Forgot Password?'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: _loading
                              ? const Center(child: CircularProgressIndicator(color: HarborColors.gold))
                              : GoldButton(label: 'Login', icon: Icons.login_rounded, onPressed: _login),
                        ),
                        const SizedBox(height: 20),
                        Center(
                          child: TextButton(
                            onPressed: () => Navigator.pushNamed(context, AppRoutes.signup),
                            child: const Text("Don't have an account? Sign Up", style: TextStyle(color: HarborColors.gold)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
