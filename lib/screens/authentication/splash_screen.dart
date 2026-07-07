import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../routes/app_routes.dart';
import '../../services/auth/auth_service.dart';
import '../../widgets/premium_widgets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  final _auth = AuthService();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..forward();
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _scale = Tween(
      begin: .82,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
    _route();
  }

  Future<void> _route() async {
    await Future<void>.delayed(const Duration(milliseconds: 2300));
    if (!mounted) return;
    final navigator = Navigator.of(context);
    if (await _auth.isRememberedAdmin()) {
      navigator.pushReplacementNamed(AppRoutes.admin);
    } else if (_auth.currentUser != null) {
      navigator.pushReplacementNamed(AppRoutes.userHome);
    } else {
      navigator.pushReplacementNamed(AppRoutes.onboarding);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);

    final double lottieHeight = (screenSize.height * 0.22).clamp(100.0, 180.0);
    final double logoSize = (screenSize.height * 0.12).clamp(60.0, 90.0);
    final double spacing = (screenSize.height * 0.02).clamp(12.0, 24.0);
    final double fontSize = (screenSize.height * 0.02).clamp(12.0, 16.0);

    return Scaffold(
      body: HarborBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: FadeTransition(
                  opacity: _fade,
                  child: ScaleTransition(
                    scale: _scale,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          height: lottieHeight,
                          child: Lottie.network(
                            'https://assets9.lottiefiles.com/packages/lf20_qp1q7mct.json',
                            repeat: true,
                            errorBuilder: (_, _, _) => Icon(
                              Icons.laptop_mac_rounded,
                              size: lottieHeight * 0.5,
                              color: HarborColors.gold.withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                        SizedBox(height: spacing),
                        HarborLogo(size: logoSize),
                        SizedBox(height: spacing),
                        Text(
                          'Premium Laptops. Endless Possibilities.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: .72),
                            fontSize: fontSize,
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
