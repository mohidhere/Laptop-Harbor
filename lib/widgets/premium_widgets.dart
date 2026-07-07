import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

import '../models/entities.dart';

class HarborColors {
  static const gold = Color(0xFFD4AF37);
  static const goldLight = Color(0xFFFFD66B);
  static const secondary = Color(0xFF121212);
  static const background = Color(0xFF1A1A1A);
  static const card = Color(0xFF222222);
  static const border = Color(0x33D4AF37);
  static const danger = Color(0xFFE06464);
  static const success = Color(0xFF6CCB7F);
}

final moneyFormat = NumberFormat.currency(symbol: r'$', decimalDigits: 0);

ThemeData harborTheme() {
  final baseText = GoogleFonts.interTextTheme(ThemeData.dark().textTheme);
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: HarborColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: HarborColors.gold,
      brightness: Brightness.dark,
      primary: HarborColors.gold,
      secondary: HarborColors.goldLight,
      surface: HarborColors.card,
    ),
    textTheme: baseText.copyWith(
      headlineLarge: GoogleFonts.poppins(fontWeight: FontWeight.w800, color: Colors.white),
      headlineMedium: GoogleFonts.poppins(fontWeight: FontWeight.w800, color: Colors.white),
      titleLarge: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: Colors.white),
      titleMedium: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: Colors.white),
      bodyMedium: GoogleFonts.inter(color: Colors.white.withValues(alpha: .84)),
      labelLarge: GoogleFonts.inter(fontWeight: FontWeight.w800),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      foregroundColor: Colors.white,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: .045),
      hintStyle: TextStyle(color: Colors.white.withValues(alpha: .42)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: HarborColors.border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: HarborColors.border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: HarborColors.gold)),
    ),
  );
}

class HarborBackground extends StatelessWidget {
  const HarborBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: HarborColors.background),
      child: Stack(
        children: [
          Positioned(top: -120, right: -80, child: _Glow(size: 260, opacity: .15)),
          Positioned(bottom: -80, left: -70, child: _Glow(size: 220, opacity: .13)),
          child,
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [HarborColors.gold.withValues(alpha: opacity), Colors.transparent]),
      ),
    );
  }
}

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final card = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: padding,
          decoration: BoxDecoration(
            color: HarborColors.card.withValues(alpha: .76),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor ?? HarborColors.border),
            boxShadow: [
              BoxShadow(color: HarborColors.gold.withValues(alpha: .08), blurRadius: 24, offset: const Offset(0, 14)),
              BoxShadow(color: Colors.black.withValues(alpha: .32), blurRadius: 18, offset: const Offset(0, 10)),
            ],
          ),
          child: child,
        ),
      ),
    );
    if (onTap == null) return card;
    return InkWell(borderRadius: BorderRadius.circular(16), onTap: onTap, child: card);
  }
}

class GoldButton extends StatefulWidget {
  const GoldButton({super.key, required this.label, required this.onPressed, this.icon, this.expanded = true});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expanded;

  @override
  State<GoldButton> createState() => _GoldButtonState();
}

class _GoldButtonState extends State<GoldButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final button = MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 160),
        scale: _hovered ? 1.025 : 1,
        child: FilledButton.icon(
          onPressed: widget.onPressed,
          icon: Icon(widget.icon ?? Icons.arrow_forward_rounded, size: 18),
          label: Text(widget.label, overflow: TextOverflow.ellipsis),
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 50),
            backgroundColor: HarborColors.gold,
            foregroundColor: Colors.black,
            disabledBackgroundColor: HarborColors.gold.withValues(alpha: .34),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: GoogleFonts.inter(fontWeight: FontWeight.w900),
          ),
        ),
      ),
    );
    return widget.expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class HarborLogo extends StatelessWidget {
  const HarborLogo({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: HarborColors.gold.withValues(alpha: .45)),
            boxShadow: [BoxShadow(color: HarborColors.gold.withValues(alpha: .25), blurRadius: 36)],
          ),
          child: Icon(Icons.laptop_mac_rounded, color: HarborColors.gold, size: size * .54),
        ),
        const SizedBox(height: 12),
        Text.rich(
          TextSpan(
            text: 'Laptop',
            style: Theme.of(context).textTheme.headlineMedium,
            children: const [TextSpan(text: 'Harbor', style: TextStyle(color: HarborColors.gold))],
          ),
        ),
      ],
    );
  }
}

class ImageTile extends StatelessWidget {
  const ImageTile({super.key, required this.url, this.fit = BoxFit.cover, this.icon = Icons.laptop_mac_rounded});

  final String url;
  final BoxFit fit;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return Container(color: Colors.white.withValues(alpha: .04), child: Icon(icon, color: HarborColors.gold, size: 36));
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      fadeInDuration: const Duration(milliseconds: 260),
      fadeOutDuration: const Duration(milliseconds: 120),
      placeholderFadeInDuration: const Duration(milliseconds: 220),
      useOldImageOnUrlChange: true,
      placeholder: (_, _) => shimmerBox(),
      errorWidget: (_, _, _) => Container(color: Colors.white.withValues(alpha: .04), child: Icon(icon, color: HarborColors.gold, size: 34)),
    );
  }
}

Widget shimmerBox({double height = 120, double radius = 12}) {
  return Shimmer.fromColors(
    baseColor: HarborColors.card,
    highlightColor: Colors.white.withValues(alpha: .08),
    child: Container(height: height, decoration: BoxDecoration(color: HarborColors.card, borderRadius: BorderRadius.circular(radius))),
  );
}

class ProductCard extends StatefulWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onOpen,
    required this.onCart,
    required this.onWishlist,
    this.isWishlisted = false,
  });

  final Product product;
  final VoidCallback onOpen;
  final VoidCallback onCart;
  final Future<void> Function()? onWishlist;
  final bool isWishlisted;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _hover = false;
  bool _isWishlisted = false;

  @override
  void initState() {
    super.initState();
    _isWishlisted = widget.isWishlisted;
  }

  @override
  void didUpdateWidget(covariant ProductCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isWishlisted != widget.isWishlisted) {
      _isWishlisted = widget.isWishlisted;
    }
  }

  Future<void> _handleWishlistTap() async {
    if (widget.onWishlist == null) return;
    final nextValue = !_isWishlisted;
    setState(() => _isWishlisted = nextValue);
    try {
      await widget.onWishlist!();
    } catch (_) {
      if (mounted) {
        setState(() => _isWishlisted = widget.isWishlisted);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 180),
        scale: _hover ? 1.02 : 1,
        child: GlassCard(
          onTap: widget.onOpen,
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Hero(
                        tag: 'product-${widget.product.id}',
                        child: ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(16)), child: ImageTile(url: widget.product.imageUrl)),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: WishlistHeartButton(
                        isWishlisted: _isWishlisted,
                        onTap: _handleWishlistTap,
                        padding: const EdgeInsets.all(8),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(widget.product.brand, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white.withValues(alpha: .55), fontSize: 12)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: Text(moneyFormat.format(widget.product.salePrice), style: const TextStyle(color: HarborColors.gold, fontWeight: FontWeight.w900))),
                        const Icon(Icons.star_rounded, color: HarborColors.gold, size: 16),
                        Text(widget.product.rating.toStringAsFixed(1), style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 38,
                      child: OutlinedButton.icon(
                        onPressed: widget.onCart,
                        icon: const Icon(Icons.shopping_cart_outlined, size: 17),
                        label: const Text('Add'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: HarborColors.gold,
                          side: const BorderSide(color: HarborColors.gold),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WishlistHeartButton extends StatefulWidget {
  const WishlistHeartButton({
    super.key,
    required this.isWishlisted,
    required this.onTap,
    this.size = 20,
    this.padding = const EdgeInsets.all(10),
    this.backgroundColor = const Color(0x7A000000),
    this.activeColor = HarborColors.danger,
    this.inactiveColor = Colors.white,
  });

  final bool isWishlisted;
  final Future<void> Function()? onTap;
  final double size;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;
  final Color activeColor;
  final Color inactiveColor;

  @override
  State<WishlistHeartButton> createState() => _WishlistHeartButtonState();
}

class _WishlistHeartButtonState extends State<WishlistHeartButton> {
  bool _pressed = false;

  Future<void> _handleTap() async {
    if (widget.onTap == null) return;
    setState(() => _pressed = true);
    await Future<void>.delayed(const Duration(milliseconds: 90));
    if (!mounted) return;
    setState(() => _pressed = false);
    await widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final icon = widget.isWishlisted ? Icons.favorite_rounded : Icons.favorite_border_rounded;
    final color = widget.isWishlisted ? widget.activeColor : widget.inactiveColor;

    return AnimatedScale(
      duration: const Duration(milliseconds: 220),
      scale: _pressed ? 0.86 : 1,
      child: Material(
        color: widget.backgroundColor,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: _handleTap,
          borderRadius: BorderRadius.circular(999),
          child: Padding(
            padding: widget.padding,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
              child: Icon(
                key: ValueKey(icon),
                icon,
                color: color,
                size: widget.size,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
        if (action != null) TextButton(onPressed: onAction, child: Text(action!, style: const TextStyle(color: HarborColors.gold))),
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.message});

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: GlassCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: HarborColors.gold, size: 46),
              const SizedBox(height: 16),
              Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withValues(alpha: .62))),
            ],
          ),
        ),
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.icon, required this.label, required this.value, this.caption});

  final IconData icon;
  final String label;
  final String value;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: HarborColors.gold.withValues(alpha: .16), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: HarborColors.gold),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white.withValues(alpha: .62), fontSize: 12)),
                const SizedBox(height: 4),
                Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium),
                if (caption != null) Text(caption!, style: const TextStyle(color: HarborColors.success, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void showHarborSnack(BuildContext context, String message, {Duration duration = const Duration(seconds: 2), IconData? icon, bool error = false}) {
  if (!context.mounted) return;
  final displayIcon = error ? Icons.error_rounded : icon;
  final iconColor = error ? HarborColors.danger : HarborColors.gold;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      duration: duration,
      content: Row(
        children: [
          if (displayIcon != null) ...[
            Icon(displayIcon, color: iconColor, size: 18),
            const SizedBox(width: 10),
          ],
          Expanded(child: Text(message, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600))),
        ],
      ),
      behavior: SnackBarBehavior.floating,
      backgroundColor: HarborColors.card,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: HarborColors.border)),
    ),
  );
}
