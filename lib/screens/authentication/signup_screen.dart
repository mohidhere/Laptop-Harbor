import 'package:flutter/material.dart';

import '../../routes/app_routes.dart';
import '../../services/auth/auth_service.dart';
import '../../widgets/premium_widgets.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _password = TextEditingController();
  final _auth = AuthService();
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _address.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await _auth.register(name: _name.text, email: _email.text, password: _password.text, phone: _phone.text, address: _address.text);
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.userHome, (_) => false);
    } catch (error) {
      showHarborSnack(context, error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: HarborBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: GlassCard(
                  child: Form(
                    key: _formKey,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth > 500;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Create Account', style: Theme.of(context).textTheme.headlineMedium),
                            const SizedBox(height: 18),
                            if (isWide) ...[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _name,
                                      decoration: const InputDecoration(labelText: 'Full Name'),
                                      validator: (v) => v != null && v.trim().length > 2 ? null : 'Enter your name',
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _email,
                                      decoration: const InputDecoration(labelText: 'Email Address'),
                                      validator: (v) => v != null && v.contains('@') ? null : 'Enter a valid email',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _phone,
                                      decoration: const InputDecoration(labelText: 'Phone Number'),
                                      validator: (v) => v != null && v.trim().length >= 8 ? null : 'Enter a valid phone number',
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _password,
                                      obscureText: true,
                                      decoration: const InputDecoration(labelText: 'Password'),
                                      validator: (v) => v != null && v.length >= 6 ? null : 'Minimum 6 characters',
                                    ),
                                  ),
                                ],
                              ),
                            ] else ...[
                              TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Full Name'), validator: (v) => v != null && v.trim().length > 2 ? null : 'Enter your name'),
                              const SizedBox(height: 12),
                              TextFormField(controller: _email, decoration: const InputDecoration(labelText: 'Email Address'), validator: (v) => v != null && v.contains('@') ? null : 'Enter a valid email'),
                              const SizedBox(height: 12),
                              TextFormField(controller: _phone, decoration: const InputDecoration(labelText: 'Phone Number'), validator: (v) => v != null && v.trim().length >= 8 ? null : 'Enter a valid phone number'),
                              const SizedBox(height: 12),
                              TextFormField(controller: _password, obscureText: true, decoration: const InputDecoration(labelText: 'Password'), validator: (v) => v != null && v.length >= 6 ? null : 'Minimum 6 characters'),
                            ],
                            const SizedBox(height: 12),
                            TextFormField(controller: _address, decoration: const InputDecoration(labelText: 'Shipping Address'), validator: (v) => v != null && v.trim().length > 8 ? null : 'Enter your address'),
                            const SizedBox(height: 22),
                            _loading ? const Center(child: CircularProgressIndicator(color: HarborColors.gold)) : GoldButton(label: 'Create Account', icon: Icons.person_add_alt_1_rounded, onPressed: _signup),
                          ],
                        );
                      },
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
