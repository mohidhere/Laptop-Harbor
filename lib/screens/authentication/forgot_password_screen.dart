import 'package:flutter/material.dart';

import '../../services/auth/auth_service.dart';
import '../../widgets/premium_widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  final _auth = AuthService();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _loading = true);
    try {
      await _auth.sendPasswordReset(_email.text);
      if (!mounted) return;
      showHarborSnack(context, 'Password reset email sent.');
      Navigator.pop(context);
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
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: GlassCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Forgot Password', style: Theme.of(context).textTheme.headlineMedium),
                        const SizedBox(height: 12),
                        Text('Enter your Firebase account email and we will send a reset link.', style: TextStyle(color: Colors.white.withValues(alpha: .65))),
                        const SizedBox(height: 20),
                        TextField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email Address', prefixIcon: Icon(Icons.mail_outline_rounded))),
                        const SizedBox(height: 20),
                        _loading ? const Center(child: CircularProgressIndicator(color: HarborColors.gold)) : GoldButton(label: 'Send Reset Link', icon: Icons.send_rounded, onPressed: _send),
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
