import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../routes/app_routes.dart';
import '../../widgets/premium_widgets.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _page = PageController();
  int _index = 0;

  final _slides = const [
    ('Find Your Next Machine', 'Compare premium laptops, accessories, and deals in one polished marketplace.', Icons.search_rounded),
    ('Secure Checkout', 'Cart, checkout, payments, orders, and tracking stay connected to your account.', Icons.lock_rounded),
    ('Built For Admins Too', 'The admin dashboard manages products, categories, orders, users, reviews, and reports.', Icons.dashboard_customize_rounded),
  ];

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final maxContentWidth = screenSize.width > 560 ? 560.0 : screenSize.width;
    return Scaffold(
      body: HarborBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxContentWidth),
              child: Padding(
                padding: EdgeInsets.all(screenSize.width < 360 ? 18 : 22),
                child: Column(
                  children: [
                    Expanded(
                      child: PageView.builder(
                        controller: _page,
                        onPageChanged: (value) => setState(() => _index = value),
                        itemCount: _slides.length,
                        itemBuilder: (_, i) {
                          final slide = _slides[i];
                          final screenHeight = MediaQuery.sizeOf(context).height;
                          final titleFontSize = screenSize.width < 360 ? 22.0 : null;
                          return AnimatedScale(
                            duration: const Duration(milliseconds: 350),
                            scale: _index == i ? 1 : .94,
                            child: Center(
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      height: (screenHeight * 0.25).clamp(100.0, 220.0),
                                      child: Lottie.network(
                                        'https://assets5.lottiefiles.com/packages/lf20_vnikrcia.json',
                                        errorBuilder: (_, _, _) => Icon(
                                          slide.$3,
                                          color: HarborColors.gold,
                                          size: (screenHeight * 0.15).clamp(60.0, 110.0),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    Text(
                                      slide.$1,
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: titleFontSize),
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      slide.$2,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white.withValues(alpha: .66), height: 1.45),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _slides.length,
                        (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _index == i ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(color: _index == i ? HarborColors.gold : Colors.white24, borderRadius: BorderRadius.circular(99)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    GoldButton(
                      label: _index == _slides.length - 1 ? 'Start Shopping' : 'Continue',
                      onPressed: () {
                        if (_index == _slides.length - 1) {
                          Navigator.pushReplacementNamed(context, AppRoutes.login);
                        } else {
                          _page.nextPage(duration: const Duration(milliseconds: 360), curve: Curves.easeOutCubic);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
