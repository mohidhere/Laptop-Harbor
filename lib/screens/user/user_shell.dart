import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/entities.dart';
import '../../routes/app_routes.dart';
import '../../services/auth/auth_service.dart';
import '../../services/firestore/firestore_service.dart';
import '../../widgets/premium_widgets.dart';

class UserShell extends StatefulWidget {
  const UserShell({super.key});

  @override
  State<UserShell> createState() => _UserShellState();
}

class _UserShellState extends State<UserShell> {
  final _firestore = FirestoreService();
  final _auth = AuthService();
  int _index = 0;

  User? get _user => FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    final user = _user;
    if (user == null) {
      return const LoginRedirect();
    }
    final pages = [
      HomePage(userId: user.uid),
      SearchPage(userId: user.uid),
      AccessoriesPage(userId: user.uid),
      WishlistPage(userId: user.uid),
      CartPage(userId: user.uid),
      ProfilePage(userId: user.uid),
    ];
    return Scaffold(
      drawer: _UserDrawer(
        userId: user.uid,
        onSignOut: () async {
          await _auth.signOut();
          if (context.mounted) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.login,
              (_) => false,
            );
          }
        },
      ),
      body: HarborBackground(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          reverseDuration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeOutCubic,
          transitionBuilder: (child, animation) {
            final offsetAnimation = Tween<Offset>(
              begin: const Offset(0, 0.035),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
            return FadeTransition(
              opacity: CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              child: SlideTransition(position: offsetAnimation, child: child),
            );
          },
          child: pages[_index],
        ),
      ),
      bottomNavigationBar: StreamBuilder<List<CartItem>>(
        stream: _firestore.cartStream(user.uid),
        builder: (context, snapshot) {
          final cartCount =
              snapshot.data?.fold<int>(0, (sum, item) => sum + item.quantity) ??
              0;
          return BottomNavigationBar(
            currentIndex: _index,
            onTap: (value) => setState(() => _index = value),
            type: BottomNavigationBarType.fixed,
            backgroundColor: HarborColors.secondary,
            selectedItemColor: HarborColors.gold,
            unselectedItemColor: Colors.white70,
            selectedFontSize: 12,
            unselectedFontSize: 12,
            selectedLabelStyle: const TextStyle(height: 1.0, fontWeight: FontWeight.w700),
            unselectedLabelStyle: const TextStyle(height: 1.0),
            showSelectedLabels: true,
            showUnselectedLabels: true,
            items: [
              const BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.search_rounded),
                label: 'Search',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.watch_outlined),
                activeIcon: Icon(Icons.watch_rounded),
                label: 'Accessories',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.favorite_border_rounded),
                activeIcon: Icon(Icons.favorite_rounded),
                label: 'Wishlist',
              ),
              BottomNavigationBarItem(
                icon: Badge(
                  isLabelVisible: cartCount > 0,
                  label: Text('$cartCount'),
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
                activeIcon: Badge(
                  isLabelVisible: cartCount > 0,
                  label: Text('$cartCount'),
                  child: const Icon(Icons.shopping_cart_rounded),
                ),
                label: 'Cart',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.person_outline_rounded),
                activeIcon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          );
        },
      ),
    );
  }
}

class LoginRedirect extends StatefulWidget {
  const LoginRedirect({super.key});

  @override
  State<LoginRedirect> createState() => _LoginRedirectState();
}

class _LoginRedirectState extends State<LoginRedirect> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: HarborBackground(
      child: Center(child: CircularProgressIndicator(color: HarborColors.gold)),
    ),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.userId});

  final String userId;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _firestore = FirestoreService();
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _addToCart(Product product) async {
    await _firestore.addToCart(widget.userId, product);
    if (mounted) showHarborSnack(context, '${product.name} added to cart.');
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: CustomScrollView(
            key: const ValueKey('home'),
            slivers: [
              SliverAppBar(
                floating: true,
                title: const Text('LaptopHarbor'),
                leading: Builder(
                  builder: (context) => IconButton(
                    icon: const Icon(Icons.menu_rounded),
                    onPressed: () => Scaffold.of(context).openDrawer(),
                  ),
                ),
                actions: [
                  IconButton(
                    onPressed: () => Navigator.push(
                      context,
                      _fadeRoute(const SupportPage()),
                    ),
                    icon: const Icon(Icons.notifications_none_rounded),
                  ),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 90),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    TextField(
                      controller: _search,
                      readOnly: true,
                      onTap: () => Navigator.push(
                        context,
                        _fadeRoute(
                          SearchPage(userId: widget.userId, isStandalone: true),
                        ),
                      ),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search_rounded),
                        hintText: 'Search laptops, brands...',
                      ),
                    ),
                    const SizedBox(height: 18),
                    const _BannerSlider(),
                    const SizedBox(height: 20),
                    const SectionHeader(
                      title: 'Categories',
                      action: 'View All',
                    ),
                    SizedBox(
                      height: 96,
                      child: StreamBuilder<List<CategoryModel>>(
                        stream: _firestore.categoriesStream(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: 4,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 12),
                              itemBuilder: (_, _) => SizedBox(
                                width: 88,
                                child: shimmerBox(height: 88),
                              ),
                            );
                          }
                          final categories = snapshot.data!;
                          if (categories.isEmpty) {
                            return const EmptyState(
                              icon: Icons.category_outlined,
                              title: 'No categories yet',
                              message:
                                  'Admin-created categories will appear here.',
                            );
                          }
                          return ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: categories.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 12),
                            itemBuilder: (_, i) => _CategoryChip(
                              category: categories[i],
                              onTap: () => Navigator.push(
                                context,
                                _fadeRoute(
                                  SearchPage(
                                    userId: widget.userId,
                                    category: categories[i].name,
                                    isStandalone: true,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    const SectionHeader(
                      title: 'Featured Laptops',
                      action: 'View All',
                    ),
                    _ProductGridStream(
                      stream: _firestore.featuredProductsStream(),
                      userId: widget.userId,
                      onCart: _addToCart,
                    ),
                    const SizedBox(height: 20),
                    const SectionHeader(title: 'Best Sellers'),
                    _ProductGridStream(
                      stream: _firestore.productsStream(),
                      userId: widget.userId,
                      onCart: _addToCart,
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AccessoriesPage extends StatefulWidget {
  const AccessoriesPage({super.key, required this.userId});

  final String userId;

  @override
  State<AccessoriesPage> createState() => _AccessoriesPageState();
}

class _AccessoriesPageState extends State<AccessoriesPage> {
  final _firestore = FirestoreService();
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final crossAxisCount = width > 950 ? 4 : (width > 650 ? 3 : 2);
    final childAspectRatio = width > 950 ? 0.72 : (width > 650 ? 0.68 : 0.62);

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Padding(
            key: const ValueKey('accessories'),
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 90),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _query,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search_rounded),
                          hintText: 'Search accessories, brands...',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: StreamBuilder<List<Accessory>>(
                    stream: _firestore.accessoriesStream(query: _query.text),
                    builder: (context, snapshot) {
                      Widget content;
                      if (!snapshot.hasData) {
                        content = GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: crossAxisCount * 2,
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            childAspectRatio: childAspectRatio,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemBuilder: (_, _) => shimmerBox(height: 220),
                        );
                      } else {
                        final accessories = snapshot.data!;
                        if (accessories.isEmpty) {
                          content = const EmptyState(
                            icon: Icons.watch_outlined,
                            title: 'No accessories available',
                            message: 'Accessories created by admin will appear here.',
                          );
                        } else {
                          content = GridView.builder(
                            itemCount: accessories.length,
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              childAspectRatio: childAspectRatio,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                            itemBuilder: (_, i) {
                              final accessory = accessories[i];
                              return StreamBuilder<List<String>>(
                                stream: _firestore.wishlistIdsStream(widget.userId, collection: 'accessories'),
                                builder: (context, wishSnapshot) {
                                  final isWishlisted = (wishSnapshot.data ?? const <String>[]).contains(accessory.id);
                                  return GlassCard(
                                    onTap: () => Navigator.push(
                                      context,
                                      _fadeRoute(
                                        AccessoryDetailsPage(
                                          accessory: accessory,
                                          userId: widget.userId,
                                        ),
                                      ),
                                    ),
                                    padding: EdgeInsets.zero,
                                    child: Stack(
                                      children: [
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: ClipRRect(
                                                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                                child: ImageTile(url: accessory.imageUrl, icon: Icons.watch_outlined),
                                              ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.all(12),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    accessory.name,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    accessory.brand,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(color: Colors.white.withValues(alpha: .55), fontSize: 12),
                                                  ),
                                                  const SizedBox(height: 10),
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          moneyFormat.format(accessory.salePrice),
                                                          style: const TextStyle(color: HarborColors.gold, fontWeight: FontWeight.w900),
                                                        ),
                                                      ),
                                                      const Icon(Icons.star_rounded, color: HarborColors.gold, size: 16),
                                                      Text(accessory.rating.toStringAsFixed(1), style: const TextStyle(fontSize: 12)),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 10),
                                                  SizedBox(
                                                    width: double.infinity,
                                                    height: 38,
                                                    child: OutlinedButton.icon(
                                                      onPressed: () => FirestoreService().addAccessoryToCart(widget.userId, accessory),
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
                                        Positioned(
                                          top: 8,
                                          right: 8,
                                          child: WishlistHeartButton(
                                            isWishlisted: isWishlisted,
                                            onTap: () async {
                                              await _firestore.toggleAccessoryWishlist(widget.userId, accessory);
                                              if (!context.mounted) return;
                                              showHarborSnack(
                                                context,
                                                isWishlisted ? '💔 Removed from your Wishlist' : '❤️ Added to your Wishlist',
                                                icon: isWishlisted ? Icons.favorite_border_rounded : Icons.favorite_rounded,
                                              );
                                            },
                                            padding: const EdgeInsets.all(8),
                                            backgroundColor: Colors.black.withValues(alpha: .55),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            },
                          );
                        }
                      }
                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        reverseDuration: const Duration(milliseconds: 180),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeOutCubic,
                        transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
                        child: KeyedSubtree(key: ValueKey(snapshot.connectionState.toString() + (snapshot.data?.length.toString() ?? 'loading')), child: content),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SearchPage extends StatefulWidget {
  const SearchPage({
    super.key,
    required this.userId,
    this.category,
    this.isStandalone = false,
  });

  final String userId;
  final String? category;
  final bool isStandalone;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _firestore = FirestoreService();
  final _query = TextEditingController();
  String _category = '';

  @override
  void initState() {
    super.initState();
    _category = widget.category ?? '';
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pageContent = SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Padding(
            key: const ValueKey('search'),
            padding: EdgeInsets.fromLTRB(
              18,
              8,
              18,
              widget.isStandalone ? 18 : 90,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    if (widget.isStandalone) ...[
                      IconButton(
                        icon: const Icon(Icons.arrow_back_rounded),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: TextField(
                        controller: _query,
                        autofocus: widget.category == null,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search_rounded),
                          hintText: 'Search laptops, brands, categories',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton.filledTonal(
                      onPressed: () => _showFilters(context),
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (_category.isNotEmpty)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InputChip(
                      label: Text(_category),
                      onDeleted: () => setState(() => _category = ''),
                      deleteIconColor: HarborColors.gold,
                    ),
                  ),
                Expanded(
                  child: StreamBuilder<List<Product>>(
                    stream: _firestore.productsStream(
                      category: _category,
                      query: _query.text,
                    ),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return ListView.separated(
                          itemBuilder: (_, _) => shimmerBox(height: 120),
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemCount: 5,
                        );
                      }
                      final products = snapshot.data!;
                      if (products.isEmpty) {
                        return const EmptyState(
                          icon: Icons.search_off_rounded,
                          title: 'No laptops found',
                          message:
                              'Try another search or ask admin to add inventory.',
                        );
                      }
                      return ListView.separated(
                        itemCount: products.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => _ProductListTile(
                          product: products[i],
                          userId: widget.userId,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (widget.isStandalone) {
      return Scaffold(body: HarborBackground(child: pageContent));
    }
    return pageContent;
  }

  Future<void> _showFilters(BuildContext context) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: HarborColors.secondary,
      showDragHandle: true,
      builder: (context) => StreamBuilder<List<CategoryModel>>(
        stream: _firestore.categoriesStream(),
        builder: (context, snapshot) {
          final categories = snapshot.data ?? const <CategoryModel>[];
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Text(
                'Filter by category',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              ListTile(
                title: const Text('All Laptops'),
                leading: const Icon(Icons.laptop_mac_rounded),
                onTap: () => Navigator.pop(context, ''),
              ),
              for (final category in categories)
                ListTile(
                  title: Text(category.name),
                  leading: const Icon(Icons.category_outlined),
                  onTap: () => Navigator.pop(context, category.name),
                ),
            ],
          );
        },
      ),
    );
    if (selected != null) setState(() => _category = selected);
  }
}

class WishlistPage extends StatelessWidget {
  WishlistPage({super.key, required this.userId});

  final String userId;
  final _firestore = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Padding(
            key: const ValueKey('wishlist'),
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 90),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Wishlist',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: StreamBuilder<List<Product>>(
                    stream: _firestore.wishlistProductsStream(userId),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return ListView.separated(
                          itemBuilder: (_, _) => shimmerBox(height: 118),
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemCount: 4,
                        );
                      }
                      final products = snapshot.data!;
                      if (products.isEmpty) {
                        return const EmptyState(
                          icon: Icons.favorite_border_rounded,
                          title: 'Wishlist is empty',
                          message: 'Save premium laptops you want to revisit.',
                        );
                      }
                      return ListView.separated(
                        itemCount: products.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => _ProductListTile(
                          product: products[i],
                          userId: userId,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CartPage extends StatelessWidget {
  CartPage({super.key, required this.userId, this.isStandalone = false});

  final String userId;
  final bool isStandalone;
  final _firestore = FirestoreService();

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWide = screenWidth > 750;

    final pageContent = StreamBuilder<List<CartItem>>(
      stream: _firestore.cartStream(userId),
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <CartItem>[];
        final subtotal = items.fold<double>(0, (sum, item) => sum + item.total);
        final tax = subtotal * .07;
        final total = subtotal + tax;

        final summaryCard = GlassCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _TotalRow(label: 'Subtotal', value: moneyFormat.format(subtotal)),
              _TotalRow(label: 'Shipping', value: 'Free'),
              _TotalRow(label: 'Tax (7%)', value: moneyFormat.format(tax)),
              const Divider(color: HarborColors.border),
              _TotalRow(
                label: 'Total',
                value: moneyFormat.format(total),
                bold: true,
              ),
              const SizedBox(height: 12),
              GoldButton(
                label: 'Checkout',
                icon: Icons.payments_rounded,
                onPressed: () => Navigator.push(
                  context,
                  _fadeRoute(CheckoutPage(userId: userId, cartItems: items)),
                ),
              ),
            ],
          ),
        );

        final itemsList = !snapshot.hasData
            ? ListView.separated(
                itemBuilder: (_, _) => shimmerBox(height: 106),
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemCount: 4,
              )
            : items.isEmpty
            ? const EmptyState(
                icon: Icons.shopping_cart_outlined,
                title: 'Your cart is empty',
                message: 'Add a laptop and start checkout.',
              )
            : ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final item = items[i];
                  return GlassCard(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final compact = constraints.maxWidth < 440;
                        return compact
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: SizedBox(
                                          width: 78,
                                          height: 78,
                                          child: ImageTile(url: item.imageUrl),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.name,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context).textTheme.titleSmall,
                                            ),
                                            Text(
                                              moneyFormat.format(item.price),
                                              style: const TextStyle(
                                                color: HarborColors.gold,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      _QtyButton(
                                        icon: Icons.remove_rounded,
                                        onTap: () => _firestore.updateCartQuantity(
                                          item.id,
                                          item.quantity - 1,
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 12),
                                        child: Text(
                                          '${item.quantity}',
                                          style: const TextStyle(fontWeight: FontWeight.w900),
                                        ),
                                      ),
                                      _QtyButton(
                                        icon: Icons.add_rounded,
                                        onTap: () => _firestore.updateCartQuantity(
                                          item.id,
                                          item.quantity + 1,
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        moneyFormat.format(item.total),
                                        style: const TextStyle(fontWeight: FontWeight.w900),
                                      ),
                                    ],
                                  ),
                                ],
                              )
                            : Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: SizedBox(
                                      width: 78,
                                      height: 78,
                                      child: ImageTile(url: item.imageUrl),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context).textTheme.titleSmall,
                                        ),
                                        Text(
                                          moneyFormat.format(item.price),
                                          style: const TextStyle(
                                            color: HarborColors.gold,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            _QtyButton(
                                              icon: Icons.remove_rounded,
                                              onTap: () => _firestore.updateCartQuantity(
                                                item.id,
                                                item.quantity - 1,
                                              ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.symmetric(horizontal: 12),
                                              child: Text(
                                                '${item.quantity}',
                                                style: const TextStyle(fontWeight: FontWeight.w900),
                                              ),
                                            ),
                                            _QtyButton(
                                              icon: Icons.add_rounded,
                                              onTap: () => _firestore.updateCartQuantity(
                                                item.id,
                                                item.quantity + 1,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    moneyFormat.format(item.total),
                                    style: const TextStyle(fontWeight: FontWeight.w900),
                                  ),
                                ],
                              );
                      },
                    ),
                  );
                },
              );

        Widget content;
        if (isWide && items.isNotEmpty) {
          content = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: itemsList),
              const SizedBox(width: 20),
              Expanded(
                flex: 2,
                child: SingleChildScrollView(child: summaryCard),
              ),
            ],
          );
        } else {
          content = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: itemsList),
              if (items.isNotEmpty) ...[
                const SizedBox(height: 12),
                summaryCard,
              ],
            ],
          );
        }

        return Padding(
          key: const ValueKey('cart'),
          padding: EdgeInsets.fromLTRB(18, 8, 18, isStandalone ? 18 : 90),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (isStandalone) ...[
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    'My Cart',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(child: content),
            ],
          ),
        );
      },
    );

    final wrappedContent = SafeArea(child: pageContent);

    if (isStandalone) {
      return Scaffold(body: HarborBackground(child: wrappedContent));
    }
    return wrappedContent;
  }
}

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({
    super.key,
    required this.userId,
    required this.cartItems,
  });

  final String userId;
  final List<CartItem> cartItems;

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _firestore = FirestoreService();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  String _payment = 'Credit / Debit Card';
  int _step = 0;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (_name.text.trim().isEmpty ||
        _phone.text.trim().isEmpty ||
        _address.text.trim().isEmpty) {
      showHarborSnack(context, 'Complete shipping details.');
      return;
    }
    setState(() => _loading = true);
    final subtotal = widget.cartItems.fold<double>(
      0,
      (sum, item) => sum + item.total,
    );
    final tax = subtotal * .07;
    try {
      final id = await _firestore.createOrder(
        OrderModel(
          id: '',
          userId: widget.userId,
          customerName: _name.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim(),
          address: _address.text.trim(),
          items: widget.cartItems
              .map(
                (item) => {
                  'productId': item.productId,
                  'name': item.name,
                  'price': item.price,
                  'quantity': item.quantity,
                  'imageUrl': item.imageUrl,
                  'collection': item.collection,
                },
              )
              .toList(),
          subtotal: subtotal,
          shipping: 0,
          tax: tax,
          total: subtotal + tax,
          paymentMethod: _payment,
          status: 'Processing',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
      if (!mounted) return;
      Navigator.pushReplacement(context, _fadeRoute(PaymentPage(orderId: id)));
    } catch (error) {
      showHarborSnack(context, error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: HarborBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 750),
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  Stepper(
                    currentStep: _step,
                    onStepTapped: (value) => setState(() => _step = value),
                    controlsBuilder: (_, _) => const SizedBox.shrink(),
                    steps: [
                      Step(
                        title: const Text('Shipping'),
                        isActive: _step == 0,
                        content: _ShippingForm(
                          name: _name,
                          email: _email,
                          phone: _phone,
                          address: _address,
                        ),
                      ),
                      Step(
                        title: const Text('Payment'),
                        isActive: _step == 1,
                        content: Column(
                          children: [
                            for (final method in const [
                              'Credit / Debit Card',
                              'Easypaisa',
                              'JazzCash',
                              'Cash on Delivery',
                            ])
                              ListTile(
                                title: Text(method),
                                leading: Icon(
                                  _payment == method
                                      ? Icons.radio_button_checked_rounded
                                      : Icons.radio_button_off_rounded,
                                  color: _payment == method
                                      ? HarborColors.gold
                                      : null,
                                ),
                                onTap: () => setState(() => _payment = method),
                              ),
                          ],
                        ),
                      ),
                      Step(
                        title: const Text('Review'),
                        isActive: _step == 2,
                        content: _OrderReview(items: widget.cartItems),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (_step > 0)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => setState(() => _step--),
                            child: const Text('Back'),
                          ),
                        ),
                      if (_step > 0) const SizedBox(width: 12),
                      Expanded(
                        child: _loading
                            ? const Center(
                                child: CircularProgressIndicator(
                                  color: HarborColors.gold,
                                ),
                              )
                            : GoldButton(
                                label: _step == 2
                                    ? 'Continue to Payment'
                                    : 'Continue',
                                onPressed: _step == 2
                                    ? _placeOrder
                                    : () => setState(() => _step++),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PaymentPage extends StatelessWidget {
  const PaymentPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: HarborBackground(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: GlassCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: .5, end: 1),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.elasticOut,
                      builder: (_, value, child) =>
                          Transform.scale(scale: value, child: child),
                      child: const Icon(
                        Icons.verified_rounded,
                        color: HarborColors.gold,
                        size: 80,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Payment Step Complete',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Order #${orderId.substring(0, orderId.length > 8 ? 8 : orderId.length).toUpperCase()} is now processing.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    GoldButton(
                      label: 'Track Order',
                      icon: Icons.local_shipping_outlined,
                      onPressed: () => Navigator.pushReplacement(
                        context,
                        _fadeRoute(OrderTrackingPage(orderId: orderId)),
                      ),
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

class OrderHistoryPage extends StatelessWidget {
  OrderHistoryPage({super.key, required this.userId});

  final String userId;
  final _firestore = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order History')),
      body: HarborBackground(
        child: StreamBuilder<List<OrderModel>>(
          stream: _firestore.userOrdersStream(userId),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return ListView.separated(
                padding: const EdgeInsets.all(18),
                itemBuilder: (_, _) => shimmerBox(height: 110),
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemCount: 4,
              );
            }
            final orders = snapshot.data!;
            if (orders.isEmpty) {
              return const EmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'No orders yet',
                message: 'Completed checkouts will appear here.',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(18),
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final order = orders[i];
                return GlassCard(
                  onTap: () => Navigator.push(
                    context,
                    _fadeRoute(OrderTrackingPage(orderId: order.id)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        color: HarborColors.gold,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '#${order.id.substring(0, 8).toUpperCase()}\n${DateFormat.yMMMd().format(order.createdAt)}',
                        ),
                      ),
                      Text(
                        '${moneyFormat.format(order.total)}\n${order.status}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(color: HarborColors.gold),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class OrderTrackingPage extends StatelessWidget {
  OrderTrackingPage({super.key, required this.orderId});

  final String orderId;
  final _firestore = FirestoreService();

  @override
  Widget build(BuildContext context) {
    final stages = [
      'Order Confirmed',
      'Processing',
      'Shipped',
      'Out for Delivery',
      'Delivered',
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Order Tracking')),
      body: HarborBackground(
        child: StreamBuilder<List<OrderModel>>(
          stream: _firestore.ordersStream(),
          builder: (context, snapshot) {
            final matches = (snapshot.data ?? const <OrderModel>[]).where(
              (item) => item.id == orderId,
            );
            final order = matches.isEmpty ? null : matches.first;
            final stageIndex = order == null
                ? 1
                : stages.indexWhere(
                    (stage) =>
                        stage.toLowerCase() == order.status.toLowerCase(),
                  );
            final active = stageIndex < 0
                ? 1
                : stageIndex.clamp(0, stages.length - 1);
            return ListView(
              padding: const EdgeInsets.all(18),
              children: [
                GlassCard(
                  child: Text(
                    'Order ID: #${orderId.substring(0, orderId.length > 8 ? 8 : orderId.length).toUpperCase()}\nPlaced on ${DateFormat.yMMMd().format(order?.createdAt ?? DateTime.now())}',
                  ),
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < stages.length; i++)
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 300),
                    opacity: i <= active ? 1 : .45,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: i <= active
                            ? HarborColors.gold
                            : Colors.white24,
                        child: Icon(
                          i <= active
                              ? Icons.check_rounded
                              : Icons.circle_outlined,
                          color: Colors.black,
                        ),
                      ),
                      title: Text(stages[i]),
                      subtitle: Text(
                        i <= active
                            ? DateFormat('dd MMM, hh:mm a').format(
                                (order?.updatedAt ?? DateTime.now()).add(
                                  Duration(hours: i * 3),
                                ),
                              )
                            : 'Pending',
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                GlassCard(
                  child: SizedBox(
                    height: 160,
                    child: CustomPaint(painter: _MapPainter()),
                  ),
                ),
                const SizedBox(height: 14),
                GoldButton(
                  label: 'Need Help?',
                  icon: Icons.support_agent_rounded,
                  onPressed: () =>
                      Navigator.push(context, _fadeRoute(const SupportPage())),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class ReviewsPage extends StatefulWidget {
  const ReviewsPage({super.key, required this.userId, this.product});

  final String userId;
  final Product? product;

  @override
  State<ReviewsPage> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends State<ReviewsPage> {
  final _firestore = FirestoreService();
  final _comment = TextEditingController();
  double _rating = 5;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final product = widget.product;
    if (product == null || _comment.text.trim().isEmpty) return;
    await _firestore.addReview(
      ReviewModel(
        id: '',
        userId: widget.userId,
        productId: product.id,
        customerName:
            FirebaseAuth.instance.currentUser?.displayName ?? 'Customer',
        productName: product.name,
        rating: _rating,
        comment: _comment.text.trim(),
        status: 'Pending',
        createdAt: DateTime.now(),
      ),
    );
    _comment.clear();
    if (mounted) {
      showHarborSnack(context, 'Review submitted for admin approval.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reviews')),
      body: HarborBackground(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                if (widget.product != null)
                  GlassCard(
                    child: Column(
                      children: [
                        Slider(
                          value: _rating,
                          min: 1,
                          max: 5,
                          divisions: 4,
                          activeColor: HarborColors.gold,
                          label: _rating.toStringAsFixed(0),
                          onChanged: (value) => setState(() => _rating = value),
                        ),
                        TextField(
                          controller: _comment,
                          minLines: 2,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Write your review',
                          ),
                        ),
                        const SizedBox(height: 12),
                        GoldButton(
                          label: 'Submit Review',
                          icon: Icons.rate_review_outlined,
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 14),
                StreamBuilder<List<ReviewModel>>(
                  stream: _firestore.reviewsStream(
                    productId: widget.product?.id,
                  ),
                  builder: (context, snapshot) {
                    final reviews = (snapshot.data ?? const <ReviewModel>[])
                        .where(
                          (review) =>
                              review.status == 'Approved' ||
                              review.userId == widget.userId,
                        )
                        .toList();
                    if (!snapshot.hasData) return shimmerBox(height: 120);
                    if (reviews.isEmpty) {
                      return const EmptyState(
                        icon: Icons.reviews_outlined,
                        title: 'No reviews yet',
                        message: 'Be the first to review this laptop.',
                      );
                    }
                    return Column(
                      children: [
                        for (final review in reviews)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: GlassCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          review.customerName,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleSmall,
                                        ),
                                      ),
                                      const Icon(
                                        Icons.star_rounded,
                                        color: HarborColors.gold,
                                      ),
                                      Text(review.rating.toStringAsFixed(1)),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(review.comment),
                                  Text(
                                    review.status,
                                    style: TextStyle(
                                      color: review.status == 'Approved'
                                          ? HarborColors.success
                                          : HarborColors.gold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  ProfilePage({super.key, required this.userId});

  final String userId;
  final _firestore = FirestoreService();
  final _auth = AuthService();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: StreamBuilder<AppUser?>(
            stream: _firestore.userStream(userId),
            builder: (context, snapshot) {
              final user = snapshot.data;
              return ListView(
                key: const ValueKey('profile'),
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 90),
                children: [
                  Text(
                    'Profile',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 14),
                  GlassCard(
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 32,
                          backgroundColor: HarborColors.gold,
                          child: Icon(
                            Icons.person_rounded,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.name ??
                                    FirebaseAuth
                                        .instance
                                        .currentUser
                                        ?.displayName ??
                                    'Customer',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                user?.email ??
                                    FirebaseAuth.instance.currentUser?.email ??
                                    '',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _ProfileAction(
                    icon: Icons.history_rounded,
                    label: 'Order History',
                    onTap: () => Navigator.push(
                      context,
                      _fadeRoute(OrderHistoryPage(userId: userId)),
                    ),
                  ),
                  _ProfileAction(
                    icon: Icons.rate_review_outlined,
                    label: 'Reviews',
                    onTap: () => Navigator.push(
                      context,
                      _fadeRoute(ReviewsPage(userId: userId)),
                    ),
                  ),
                  _ProfileAction(
                    icon: Icons.support_agent_rounded,
                    label: 'Support',
                    onTap: () => Navigator.push(
                      context,
                      _fadeRoute(const SupportPage()),
                    ),
                  ),
                  _ProfileAction(
                    icon: Icons.logout_rounded,
                    label: 'Logout',
                    onTap: () async {
                      await _auth.signOut();
                      if (context.mounted) {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          AppRoutes.login,
                          (_) => false,
                        );
                      }
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class SupportPage extends StatefulWidget {
  const SupportPage({super.key});

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  final _message = TextEditingController();
  final _firestore = FirestoreService();
  bool _sending = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
    return Scaffold(
      appBar: AppBar(title: const Text('Support')),
      body: HarborBackground(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'How can we help?',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _message,
                        minLines: 5,
                        maxLines: 8,
                        decoration: const InputDecoration(labelText: 'Message'),
                      ),
                      const SizedBox(height: 12),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: _sending
                            ? const Center(
                                child: CircularProgressIndicator(
                                  color: HarborColors.gold,
                                ),
                              )
                            : GoldButton(
                                label: 'Send Support Request',
                                icon: Icons.send_rounded,
                                onPressed: () async {
                                  if (_message.text.trim().isEmpty) return;
                                  setState(() => _sending = true);
                                  try {
                                    await _firestore.createSupportRequest(
                                      userId: userId,
                                      message: _message.text.trim(),
                                    );
                                    _message.clear();
                                    if (!mounted) return;
                                    if (context.mounted) {
                                      showHarborSnack(
                                        context,
                                        'Support request saved for the service team.',
                                      );
                                    }
                                  } catch (error) {
                                    if (!mounted) return;
                                    if (context.mounted) {
                                      showHarborSnack(
                                        context,
                                        error.toString(),
                                      );
                                    }
                                  } finally {
                                    if (mounted) {
                                      setState(() => _sending = false);
                                    }
                                  }
                                },
                              ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const _SupportTile(
                  icon: Icons.call_outlined,
                  title: '+92 300 1234567',
                  subtitle: 'Daily support line',
                ),
                const _SupportTile(
                  icon: Icons.mail_outline_rounded,
                  title: 'support@laptopharbor.com',
                  subtitle: 'Email support',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AccessoryDetailsPage extends StatefulWidget {
  const AccessoryDetailsPage({
    super.key,
    required this.accessory,
    required this.userId,
  });

  final Accessory accessory;
  final String userId;

  @override
  State<AccessoryDetailsPage> createState() => _AccessoryDetailsPageState();
}

class _AccessoryDetailsPageState extends State<AccessoryDetailsPage> {
  final _firestore = FirestoreService();
  int _imageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final images = widget.accessory.imageUrls.isEmpty ? [widget.accessory.imageUrl] : widget.accessory.imageUrls;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWide = screenWidth > 750;

    final imageGallery = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AspectRatio(
          aspectRatio: isWide ? 1.0 : 1.25,
          child: GlassCard(
            padding: EdgeInsets.zero,
            child: PageView.builder(
              itemCount: images.length,
              onPageChanged: (value) => setState(() => _imageIndex = value),
              itemBuilder: (_, i) => InteractiveViewer(
                minScale: 1,
                maxScale: 3,
                child: Hero(
                  tag: 'accessory-${widget.accessory.id}',
                  child: ImageTile(url: images[i], fit: BoxFit.contain, icon: Icons.watch_outlined),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            images.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.all(3),
              width: _imageIndex == i ? 20 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: _imageIndex == i ? HarborColors.gold : Colors.white24,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
        ),
      ],
    );

    final detailsList = [
      Text(widget.accessory.name, style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 6),
      Row(
        children: [
          const Icon(Icons.star_rounded, color: HarborColors.gold, size: 20),
          Text(' ${widget.accessory.rating.toStringAsFixed(1)}'),
          const SizedBox(width: 10),
          Text(
            widget.accessory.stock > 0 ? '${widget.accessory.stock} in stock' : 'Out of stock',
            style: TextStyle(color: widget.accessory.stock > 0 ? HarborColors.success : HarborColors.danger),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            moneyFormat.format(widget.accessory.salePrice),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: HarborColors.gold),
          ),
          const SizedBox(width: 10),
          if (widget.accessory.discount > 0)
            Text(
              '${widget.accessory.discount.toStringAsFixed(0)}% OFF',
              style: const TextStyle(color: HarborColors.danger, fontWeight: FontWeight.w800),
            ),
        ],
      ),
      const SizedBox(height: 16),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          _SpecChip(label: widget.accessory.brand, icon: Icons.workspace_premium_outlined),
          _SpecChip(label: widget.accessory.category, icon: Icons.category_outlined),
        ],
      ),
      const SizedBox(height: 18),
      Text('Description', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      Text(widget.accessory.description, style: const TextStyle(height: 1.55)),
      const SizedBox(height: 22),
      Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _firestore.addAccessoryToCart(widget.userId, widget.accessory),
              icon: const Icon(Icons.shopping_cart_outlined),
              label: const Text('Add to Cart'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GoldButton(
              label: 'Buy Now',
              icon: Icons.flash_on_rounded,
              onPressed: () async {
                await _firestore.addAccessoryToCart(widget.userId, widget.accessory);
                if (context.mounted) {
                  Navigator.push(context, _fadeRoute(CartPage(userId: widget.userId, isStandalone: true)));
                }
              },
            ),
          ),
        ],
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.accessory.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          StreamBuilder<List<String>>(
            stream: _firestore.wishlistIdsStream(widget.userId, collection: 'accessories'),
            builder: (context, snapshot) {
              final isWishlisted = (snapshot.data ?? const <String>[]).contains(widget.accessory.id);
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: WishlistHeartButton(
                  isWishlisted: isWishlisted,
                  onTap: () async {
                    await _firestore.toggleAccessoryWishlist(widget.userId, widget.accessory);
                    if (!context.mounted) return;
                    showHarborSnack(
                      context,
                      isWishlisted ? '💔 Removed from your Wishlist' : '❤️ Added to your Wishlist',
                      icon: isWishlisted ? Icons.favorite_border_rounded : Icons.favorite_rounded,
                    );
                  },
                  size: 19,
                  padding: const EdgeInsets.all(8),
                  backgroundColor: Colors.black.withValues(alpha: .45),
                ),
              );
            },
          ),
        ],
      ),
      body: HarborBackground(
        child: isWide
            ? Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 4, child: SingleChildScrollView(child: imageGallery)),
                        const SizedBox(width: 24),
                        Expanded(flex: 5, child: ListView(padding: EdgeInsets.zero, shrinkWrap: true, children: detailsList)),
                      ],
                    ),
                  ),
                ),
              )
            : ListView(padding: const EdgeInsets.all(18), children: [imageGallery, const SizedBox(height: 18), ...detailsList]),
      ),
    );
  }
}

class ProductDetailsPage extends StatefulWidget {
  const ProductDetailsPage({
    super.key,
    required this.product,
    required this.userId,
  });

  final Product product;
  final String userId;

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  final _firestore = FirestoreService();
  int _imageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final images = widget.product.imageUrls.isEmpty
        ? [widget.product.imageUrl]
        : widget.product.imageUrls;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWide = screenWidth > 750;

    final imageGallery = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AspectRatio(
          aspectRatio: isWide ? 1.0 : 1.25,
          child: GlassCard(
            padding: EdgeInsets.zero,
            child: PageView.builder(
              itemCount: images.length,
              onPageChanged: (value) => setState(() => _imageIndex = value),
              itemBuilder: (_, i) => InteractiveViewer(
                minScale: 1,
                maxScale: 3,
                child: Hero(
                  tag: 'product-${widget.product.id}',
                  child: ImageTile(url: images[i], fit: BoxFit.contain),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            images.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.all(3),
              width: _imageIndex == i ? 20 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: _imageIndex == i ? HarborColors.gold : Colors.white24,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
        ),
      ],
    );

    final detailsList = [
      Text(
        widget.product.name,
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 6),
      Row(
        children: [
          const Icon(Icons.star_rounded, color: HarborColors.gold, size: 20),
          Text(' ${widget.product.rating.toStringAsFixed(1)}'),
          const SizedBox(width: 10),
          Text(
            widget.product.stock > 0
                ? '${widget.product.stock} in stock'
                : 'Out of stock',
            style: TextStyle(
              color: widget.product.stock > 0
                  ? HarborColors.success
                  : HarborColors.danger,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            moneyFormat.format(widget.product.salePrice),
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(color: HarborColors.gold),
          ),
          const SizedBox(width: 10),
          if (widget.product.discount > 0)
            Text(
              '${widget.product.discount.toStringAsFixed(0)}% OFF',
              style: const TextStyle(
                color: HarborColors.danger,
                fontWeight: FontWeight.w800,
              ),
            ),
        ],
      ),
      const SizedBox(height: 16),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          _SpecChip(
            label: widget.product.brand,
            icon: Icons.workspace_premium_outlined,
          ),
          _SpecChip(
            label: widget.product.category,
            icon: Icons.category_outlined,
          ),
          for (final entry in widget.product.specs.entries.take(4))
            _SpecChip(
              label: '${entry.key}: ${entry.value}',
              icon: Icons.memory_rounded,
            ),
        ],
      ),
      const SizedBox(height: 18),
      Text('Description', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      Text(widget.product.description, style: const TextStyle(height: 1.55)),
      const SizedBox(height: 22),
      Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () =>
                  _firestore.addToCart(widget.userId, widget.product),
              icon: const Icon(Icons.shopping_cart_outlined),
              label: const Text('Add to Cart'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GoldButton(
              label: 'Buy Now',
              icon: Icons.flash_on_rounded,
              onPressed: () async {
                await _firestore.addToCart(widget.userId, widget.product);
                if (context.mounted) {
                  Navigator.push(
                    context,
                    _fadeRoute(
                      CartPage(userId: widget.userId, isStandalone: true),
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.product.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          StreamBuilder<List<String>>(
            stream: _firestore.wishlistIdsStream(widget.userId, collection: 'products'),
            builder: (context, snapshot) {
              final isWishlisted = (snapshot.data ?? const <String>[]).contains(widget.product.id);
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: WishlistHeartButton(
                  isWishlisted: isWishlisted,
                  onTap: () async {
                    await _firestore.toggleWishlist(widget.userId, widget.product);
                    if (!context.mounted) return;
                    showHarborSnack(
                      context,
                      isWishlisted ? '💔 Removed from your Wishlist' : '❤️ Added to your Wishlist',
                      icon: isWishlisted ? Icons.favorite_border_rounded : Icons.favorite_rounded,
                    );
                  },
                  size: 19,
                  padding: const EdgeInsets.all(8),
                  backgroundColor: Colors.black.withValues(alpha: .45),
                ),
              );
            },
          ),
          IconButton(
            onPressed: () => Navigator.push(
              context,
              _fadeRoute(
                ReviewsPage(userId: widget.userId, product: widget.product),
              ),
            ),
            icon: const Icon(Icons.rate_review_outlined),
          ),
        ],
      ),
      body: HarborBackground(
        child: isWide
            ? Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 4,
                          child: SingleChildScrollView(child: imageGallery),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 5,
                          child: ListView(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            children: detailsList,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  imageGallery,
                  const SizedBox(height: 18),
                  ...detailsList,
                ],
              ),
      ),
    );
  }
}

class _ProductGridStream extends StatelessWidget {
  const _ProductGridStream({
    required this.stream,
    required this.userId,
    required this.onCart,
  });

  final Stream<List<Product>> stream;
  final String userId;
  final Future<void> Function(Product product) onCart;

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();
    final double width = MediaQuery.sizeOf(context).width;
    final int crossAxisCount = width > 950 ? 4 : (width > 650 ? 3 : 2);
    final double childAspectRatio = width > 950
        ? 0.72
        : (width > 650 ? 0.68 : 0.62);

    return StreamBuilder<List<Product>>(
      stream: stream,
      builder: (context, snapshot) {
        Widget content;
        
        // Handle error state
        if (snapshot.hasError) {
          content = SizedBox(
            height: 260,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline_rounded, size: 40, color: HarborColors.danger),
                  const SizedBox(height: 8),
                  const Text('Error loading products', style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          );
        }
        // Handle loading state
        else if (!snapshot.hasData) {
          content = SizedBox(
            height: 260,
            child: GridView.count(
              crossAxisCount: crossAxisCount,
              childAspectRatio: childAspectRatio,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: List.generate(
                crossAxisCount,
                (_) => shimmerBox(height: 240),
              ),
            ),
          );
        }
        // Handle data state
        else {
          final products = snapshot.data!;
          if (products.isEmpty) {
            content = const SizedBox(
              height: 260,
              child: Center(
                child: EmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: 'No featured laptops yet',
                  message: 'Admin will add featured laptops soon.',
                ),
              ),
            );
          } else {
            content = StreamBuilder<List<String>>(
              stream: firestore.wishlistIdsStream(userId, collection: 'products'),
              builder: (context, wish) {
                final wishIds = wish.data ?? const <String>[];
                return GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: products.length > crossAxisCount * 2
                      ? crossAxisCount * 2
                      : products.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    childAspectRatio: childAspectRatio,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemBuilder: (_, i) {
                    final product = products[i];
                    return ProductCard(
                      product: product,
                      isWishlisted: wishIds.contains(product.id),
                      onOpen: () => Navigator.push(
                        context,
                        _fadeRoute(
                          ProductDetailsPage(product: product, userId: userId),
                        ),
                      ),
                      onCart: () => onCart(product),
                      onWishlist: () async {
                        final wasWishlisted = wishIds.contains(product.id);
                        await firestore.toggleWishlist(userId, product);
                        if (context.mounted) {
                          showHarborSnack(
                            context,
                            wasWishlisted ? '💔 Removed from your Wishlist' : '❤️ Added to your Wishlist',
                            icon: wasWishlisted ? Icons.favorite_border_rounded : Icons.favorite_rounded,
                          );
                        }
                      },
                    );
                  },
                );
              },
            );
          }
        }
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          reverseDuration: const Duration(milliseconds: 180),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeOutCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: child,
          ),
          child: KeyedSubtree(key: ValueKey(snapshot.connectionState.toString() + (snapshot.data?.length.toString() ?? 'loading')), child: content),
        );
      },
    );
  }
}

class _ProductListTile extends StatelessWidget {
  const _ProductListTile({required this.product, required this.userId});

  final Product product;
  final String userId;

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();
    return GlassCard(
      onTap: () => Navigator.push(
        context,
        _fadeRoute(ProductDetailsPage(product: product, userId: userId)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 460;
          return compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: 96,
                            height: 86,
                            child: Hero(
                              tag: 'product-${product.id}',
                              child: ImageTile(url: product.imageUrl),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                '${product.brand} • ${product.category}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Text(
                                    moneyFormat.format(product.salePrice),
                                    style: const TextStyle(
                                      color: HarborColors.gold,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const Spacer(),
                                  const Icon(
                                    Icons.star_rounded,
                                    color: HarborColors.gold,
                                    size: 16,
                                  ),
                                  Text(product.rating.toStringAsFixed(1)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        onPressed: () => firestore.addToCart(userId, product),
                        icon: const Icon(
                          Icons.add_shopping_cart_rounded,
                          color: HarborColors.gold,
                        ),
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 96,
                        height: 86,
                        child: Hero(
                          tag: 'product-${product.id}',
                          child: ImageTile(url: product.imageUrl),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            '${product.brand} • ${product.category}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Text(
                                moneyFormat.format(product.salePrice),
                                style: const TextStyle(
                                  color: HarborColors.gold,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const Spacer(),
                              const Icon(
                                Icons.star_rounded,
                                color: HarborColors.gold,
                                size: 16,
                              ),
                              Text(product.rating.toStringAsFixed(1)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => firestore.addToCart(userId, product),
                      icon: const Icon(
                        Icons.add_shopping_cart_rounded,
                        color: HarborColors.gold,
                      ),
                    ),
                  ],
                );
        },
      ),
    );
  }
}

class _BannerSlider extends StatefulWidget {
  const _BannerSlider();

  @override
  State<_BannerSlider> createState() => _BannerSliderState();
}

class _BannerSliderState extends State<_BannerSlider> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banners = const [
      _BannerData(
        title: 'Premium Performance',
        subtitle: 'Up to 40% OFF',
        icon: Icons.bolt_rounded,
      ),
      _BannerData(
        title: 'Creator Workstations',
        subtitle: 'RTX graphics, vivid displays',
        icon: Icons.palette_outlined,
      ),
      _BannerData(
        title: 'Student Essentials',
        subtitle: 'Portable power for campus',
        icon: Icons.school_outlined,
      ),
    ];
    return SizedBox(
      height: 168,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            onPageChanged: (value) => setState(() => _index = value),
            itemCount: banners.length,
            itemBuilder: (_, i) {
              final banner = banners[i];
              return GlassCard(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 460;
                    return compact
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(banner.icon, color: HarborColors.gold, size: 50),
                              const SizedBox(height: 8),
                              Text(
                                banner.title,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                banner.subtitle,
                                style: const TextStyle(
                                  color: HarborColors.gold,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: () {},
                                child: const Text('Shop Now'),
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      banner.title,
                                      style: Theme.of(context).textTheme.titleLarge,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      banner.subtitle,
                                      style: const TextStyle(
                                        color: HarborColors.gold,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    FilledButton(
                                      onPressed: () {},
                                      child: const Text('Shop Now'),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(banner.icon, color: HarborColors.gold, size: 72),
                            ],
                          );
                  },
                ),
              );
            },
          ),
          Positioned(
            bottom: 12,
            right: 18,
            child: Row(
              children: List.generate(
                banners.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.all(3),
                  width: _index == i ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _index == i ? HarborColors.gold : Colors.white30,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerData {
  const _BannerData({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.category, required this.onTap});

  final CategoryModel category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 94,
      child: GlassCard(
        onTap: onTap,
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.laptop_mac_rounded, color: HarborColors.gold),
            const SizedBox(height: 8),
            Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserDrawer extends StatelessWidget {
  const _UserDrawer({required this.userId, required this.onSignOut});

  final String userId;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: HarborColors.secondary,
      child: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(22),
              child: HarborLogo(size: 56),
            ),
            _DrawerAction(
              icon: Icons.history_rounded,
              label: 'Orders',
              onTap: () => Navigator.push(
                context,
                _fadeRoute(OrderHistoryPage(userId: userId)),
              ),
            ),
            _DrawerAction(
              icon: Icons.support_agent_rounded,
              label: 'Support',
              onTap: () =>
                  Navigator.push(context, _fadeRoute(const SupportPage())),
            ),
            const Spacer(),
            _DrawerAction(
              icon: Icons.logout_rounded,
              label: 'Logout',
              onTap: onSignOut,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _DrawerAction extends StatelessWidget {
  const _DrawerAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: HarborColors.gold),
    title: Text(label),
    onTap: onTap,
  );
}

class _ProfileAction extends StatelessWidget {
  const _ProfileAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: GlassCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: HarborColors.gold),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    ),
  );
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        border: Border.all(color: HarborColors.border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 17),
    ),
  );
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(
          value,
          style: TextStyle(
            color: bold ? HarborColors.gold : Colors.white,
            fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

class _ShippingForm extends StatelessWidget {
  const _ShippingForm({
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
  });

  final TextEditingController name;
  final TextEditingController email;
  final TextEditingController phone;
  final TextEditingController address;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      TextField(
        controller: name,
        decoration: const InputDecoration(labelText: 'Full Name'),
      ),
      const SizedBox(height: 10),
      TextField(
        controller: email,
        decoration: const InputDecoration(labelText: 'Email'),
      ),
      const SizedBox(height: 10),
      TextField(
        controller: phone,
        decoration: const InputDecoration(labelText: 'Phone'),
      ),
      const SizedBox(height: 10),
      TextField(
        controller: address,
        decoration: const InputDecoration(labelText: 'Shipping Address'),
      ),
    ],
  );
}

class _OrderReview extends StatelessWidget {
  const _OrderReview({required this.items});

  final List<CartItem> items;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final item in items)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(item.name),
          trailing: Text(
            '${item.quantity} x ${moneyFormat.format(item.price)}',
          ),
        ),
    ],
  );
}

class _SupportTile extends StatelessWidget {
  const _SupportTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: GlassCard(
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon, color: HarborColors.gold),
        title: Text(title),
        subtitle: Text(subtitle),
      ),
    ),
  );
}

class _SpecChip extends StatelessWidget {
  const _SpecChip({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Chip(
    avatar: Icon(icon, size: 16, color: HarborColors.gold),
    label: Text(label),
    side: const BorderSide(color: HarborColors.border),
    backgroundColor: Colors.white.withValues(alpha: .04),
  );
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = HarborColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final path = Path()
      ..moveTo(size.width * .1, size.height * .72)
      ..cubicTo(
        size.width * .28,
        size.height * .2,
        size.width * .56,
        size.height * .92,
        size.width * .88,
        size.height * .22,
      );
    canvas.drawPath(path, paint);
    canvas.drawCircle(
      Offset(size.width * .1, size.height * .72),
      8,
      Paint()..color = HarborColors.gold,
    );
    canvas.drawCircle(
      Offset(size.width * .88, size.height * .22),
      10,
      Paint()..color = HarborColors.gold,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Route<T> _fadeRoute<T>(Widget page) => PageRouteBuilder<T>(
  transitionDuration: const Duration(milliseconds: 360),
  pageBuilder: (_, _, _) => page,
  transitionsBuilder: (_, animation, _, child) => FadeTransition(
    opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
    child: child,
  ),
);