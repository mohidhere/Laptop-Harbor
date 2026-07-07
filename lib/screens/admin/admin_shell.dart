import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../models/entities.dart';
import '../../routes/app_routes.dart';
import '../../services/auth/auth_service.dart';
import '../../services/cloudinary/cloudinary_service.dart';
import '../../services/firestore/firestore_service.dart';
import '../../widgets/premium_widgets.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  final _auth = AuthService();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _index = 0;
  bool _sidebarCollapsed = false;

  final _sections = const [
    ('Dashboard', Icons.dashboard_rounded),
    ('Products', Icons.inventory_2_outlined),
    ('Accessories', Icons.watch_outlined),
    ('Categories', Icons.category_outlined),
    ('Orders', Icons.receipt_long_outlined),
    ('Users', Icons.people_outline_rounded),
    ('Reviews', Icons.star_border_rounded),
    ('Reports', Icons.bar_chart_rounded),
    ('Settings', Icons.settings_outlined),
  ];

  void _selectSection(int index) {
    setState(() => _index = index);
    if (_scaffoldKey.currentState?.hasDrawer ?? false) {
      _scaffoldKey.currentState?.closeDrawer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 1280;
    final isLaptop = width >= 1024;
    final showDrawer = !isDesktop && !isLaptop;

    final pages = [
      const AdminDashboard(),
      const AdminProductsPage(),
      const AdminAccessoriesPage(),
      const AdminCategoriesPage(),
      const AdminOrdersPage(),
      const AdminUsersPage(),
      const AdminReviewsPage(),
      const AdminReportsPage(),
      const AdminSettingsPage(),
    ];

    final sidebar = _AdminSidebar(
      sections: _sections,
      index: _index,
      collapsed: isLaptop && _sidebarCollapsed,
      onToggleCollapse: isLaptop
          ? () => setState(() => _sidebarCollapsed = !_sidebarCollapsed)
          : null,
      onSelect: _selectSection,
      onLogout: () async {
        await _auth.signOut();
        if (context.mounted) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.login,
            (_) => false,
          );
        }
      },
    );

    return Scaffold(
      key: _scaffoldKey,
      appBar: showDrawer
          ? AppBar(
              leading: IconButton(
                icon: const Icon(Icons.menu_rounded),
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              ),
              title: Text(_sections[_index].$1),
            )
          : null,
      drawer: showDrawer ? Drawer(child: sidebar) : null,
      body: HarborBackground(
        child: Row(
          children: [
            if (isDesktop)
              SizedBox(width: 244, child: sidebar)
            else if (isLaptop)
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: _sidebarCollapsed ? 88 : 244,
                child: sidebar,
              )
            else
              const SizedBox.shrink(),
            Expanded(
              child: SafeArea(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  reverseDuration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeOutCubic,
                  transitionBuilder: (child, animation) {
                    final offsetAnimation = Tween<Offset>(
                      begin: const Offset(0, 0.025),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
                    return FadeTransition(
                      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
                      child: SlideTransition(position: offsetAnimation, child: child),
                    );
                  },
                  child: Padding(
                    key: ValueKey(_index),
                    padding: const EdgeInsets.all(18),
                    child: pages[_index],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminSidebar extends StatelessWidget {
  const _AdminSidebar({
    required this.sections,
    required this.index,
    required this.collapsed,
    required this.onToggleCollapse,
    required this.onSelect,
    required this.onLogout,
  });

  final List<(String, IconData)> sections;
  final int index;
  final bool collapsed;
  final VoidCallback? onToggleCollapse;
  final ValueChanged<int> onSelect;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: HarborColors.secondary.withValues(alpha: .9),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: collapsed
                  ? const EdgeInsets.symmetric(horizontal: 8, vertical: 22)
                  : const EdgeInsets.all(22),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!collapsed) ...[
                    Expanded(child: HarborLogo(size: 54)),
                    if (onToggleCollapse != null)
                      IconButton(
                        onPressed: onToggleCollapse,
                        icon: const Icon(
                          Icons.chevron_left_rounded,
                          color: HarborColors.gold,
                        ),
                      ),
                  ] else ...[
                    if (onToggleCollapse != null)
                      IconButton(
                        onPressed: onToggleCollapse,
                        icon: const Icon(
                          Icons.menu_open_rounded,
                          color: HarborColors.gold,
                        ),
                      ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: sections.length,
                itemBuilder: (context, i) {
                  final item = sections[i];
                  return _AdminNavItem(
                    icon: item.$2,
                    label: item.$1,
                    selected: index == i,
                    collapsed: collapsed,
                    onTap: () => onSelect(i),
                  );
                },
              ),
            ),
            ListTile(
              contentPadding: collapsed
                  ? const EdgeInsets.symmetric(horizontal: 24)
                  : const EdgeInsets.symmetric(horizontal: 16),
              leading: const CircleAvatar(
                backgroundColor: HarborColors.gold,
                child: Icon(
                  Icons.admin_panel_settings_rounded,
                  color: Colors.black,
                ),
              ),
              title: collapsed ? null : const Text('Admin'),
              subtitle: collapsed ? null : const Text('Super Admin'),
              trailing: collapsed ? null : const Icon(Icons.logout_rounded),
              onTap: onLogout,
            ),
          ],
        ),
      ),
    );
  }
}

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final _firestore = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        _AdminHeader(title: 'Admin Panel', action: 'Dashboard'),
        FutureBuilder<Map<String, num>>(
          future: _firestore.dashboardTotals(),
          builder: (context, snapshot) {
            final totals =
                snapshot.data ??
                const {
                  'revenue': 0,
                  'orders': 0,
                  'customers': 0,
                  'products': 0,
                  'lowStock': 0,
                };
            final width = MediaQuery.sizeOf(context).width;
            final crossAxisCount = width >= 1280
                ? 4
                : width >= 768
                ? 2
                : 1;
            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: crossAxisCount,
              childAspectRatio: 2.4,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                StatCard(
                  icon: Icons.attach_money_rounded,
                  label: 'Total Sales',
                  value: moneyFormat.format(totals['revenue'] ?? 0),
                  caption: '+12.5%',
                ),
                StatCard(
                  icon: Icons.receipt_long_outlined,
                  label: 'Total Orders',
                  value: '${totals['orders']}',
                  caption: '+8.2%',
                ),
                StatCard(
                  icon: Icons.people_outline_rounded,
                  label: 'Total Customers',
                  value: '${totals['customers']}',
                  caption: '+15.3%',
                ),
                StatCard(
                  icon: Icons.inventory_2_outlined,
                  label: 'Total Products',
                  value: '${totals['products']}',
                  caption: '+5.7%',
                ),
                StatCard(
                  icon: Icons.warning_amber_rounded,
                  label: 'Low Stock Items',
                  value: '${totals['lowStock']}',
                  caption: 'View details',
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth > 950;
            return Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                SizedBox(
                  width: wide
                      ? constraints.maxWidth * .46
                      : constraints.maxWidth,
                  height: constraints.maxWidth < 720 ? 280 : 310,
                  child: const _SalesChart(),
                ),
                SizedBox(
                  width: wide
                      ? constraints.maxWidth * .28
                      : constraints.maxWidth,
                  height: constraints.maxWidth < 720 ? 280 : 310,
                  child: const _OrdersDonut(),
                ),
                SizedBox(
                  width: wide
                      ? constraints.maxWidth * .22
                      : constraints.maxWidth,
                  height: constraints.maxWidth < 720 ? 280 : 310,
                  child: _TopProducts(firestore: _firestore),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth > 920;
            return Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                SizedBox(
                  width: wide
                      ? constraints.maxWidth * .55
                      : constraints.maxWidth,
                  height: constraints.maxWidth < 720 ? 300 : 340,
                  child: _LatestOrders(firestore: _firestore),
                ),
                SizedBox(
                  width: wide
                      ? constraints.maxWidth * .42
                      : constraints.maxWidth,
                  height: constraints.maxWidth < 720 ? 300 : 340,
                  child: _RecentCustomers(firestore: _firestore),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class AdminProductsPage extends StatelessWidget {
  const AdminProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();
    final cloudinary = CloudinaryService();
    return Column(
      children: [
        _AdminHeader(
          title: 'Products',
          action: '+ Add Product',
          onAction: () => _showProductDialog(context),
        ),
        Expanded(
          child: StreamBuilder<List<Product>>(
            stream: firestore.productsStream(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return ListView.separated(
                  itemBuilder: (_, _) => shimmerBox(height: 72),
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemCount: 8,
                );
              }
              final products = snapshot.data!;
              if (products.isEmpty) {
                return const EmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: 'No products',
                  message: 'Add products with Cloudinary images.',
                );
              }
              return GlassCard(
                padding: EdgeInsets.zero,
                child: SizedBox(
                  width: double.infinity,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 760),
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('Image')),
                          DataColumn(label: Text('Product Name')),
                          DataColumn(label: Text('Category')),
                          DataColumn(label: Text('Price')),
                          DataColumn(label: Text('Stock')),
                          DataColumn(label: Text('Status')),
                          DataColumn(label: Text('Featured')),
                          DataColumn(label: Text('Action')),
                        ],
                        rows: [
                          for (final product in products)
                            DataRow(
                              cells: [
                                DataCell(
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: SizedBox(
                                      width: 48,
                                      height: 42,
                                      child: ImageTile(url: product.imageUrl),
                                    ),
                                  ),
                                ),
                                DataCell(Text(product.name)),
                                DataCell(Text(product.category)),
                                DataCell(
                                  Text(moneyFormat.format(product.salePrice)),
                                ),
                                DataCell(Text('${product.stock}')),
                                DataCell(
                                  _StatusPill(
                                    label: product.stock > 0
                                        ? 'Active'
                                        : 'Sold Out',
                                    success: product.stock > 0,
                                  ),
                                ),
                                DataCell(
                                  _FeaturedToggle(
                                    isFeatured: product.featured,
                                    onChanged: (value) async {
                                      try {
                                        await firestore.updateFeaturedStatus(
                                          product.id,
                                          value,
                                        );
                                      } catch (e) {
                                        if (context.mounted) {
                                          showHarborSnack(
                                            context,
                                            'Error updating featured status',
                                            error: true,
                                          );
                                        }
                                      }
                                    },
                                  ),
                                ),
                                DataCell(
                                  Row(
                                    children: [
                                      IconButton(
                                        onPressed: () => _showProductDialog(
                                          context,
                                          product: product,
                                        ),
                                        icon: const Icon(
                                          Icons.edit_rounded,
                                          color: HarborColors.gold,
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () async {
                                          if (product
                                              .imagePublicId
                                              .isNotEmpty) {
                                            try {
                                              await cloudinary.deleteImage(
                                                product.imagePublicId,
                                              );
                                            } catch (_) {}
                                          }
                                          await firestore.deleteProduct(
                                            product.id,
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          color: HarborColors.danger,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class AdminAccessoriesPage extends StatefulWidget {
  const AdminAccessoriesPage({super.key});

  @override
  State<AdminAccessoriesPage> createState() => _AdminAccessoriesPageState();
}

class _AdminAccessoriesPageState extends State<AdminAccessoriesPage> {
  final _firestore = FirestoreService();
  final _cloudinary = CloudinaryService();
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _AdminHeader(
          title: 'Accessories',
          action: '+ Add Accessory',
          onAction: () => _showAccessoryDialog(context),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search_rounded),
              hintText: 'Search accessories...',
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<List<Accessory>>(
            stream: _firestore.accessoriesStream(query: _search.text),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return ListView.separated(
                  itemBuilder: (_, _) => shimmerBox(height: 72),
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemCount: 8,
                );
              }
              final accessories = snapshot.data!;
              if (accessories.isEmpty) {
                return const EmptyState(
                  icon: Icons.watch_outlined,
                  title: 'No accessories',
                  message: 'Add accessories with Cloudinary images.',
                );
              }
              return GlassCard(
                padding: EdgeInsets.zero,
                child: SizedBox(
                  width: double.infinity,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 760),
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('Image')),
                          DataColumn(label: Text('Accessory Name')),
                          DataColumn(label: Text('Category')),
                          DataColumn(label: Text('Price')),
                          DataColumn(label: Text('Stock')),
                          DataColumn(label: Text('Status')),
                          DataColumn(label: Text('Action')),
                        ],
                        rows: [
                          for (final accessory in accessories)
                            DataRow(
                              cells: [
                                DataCell(
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: SizedBox(
                                      width: 48,
                                      height: 42,
                                      child: ImageTile(url: accessory.imageUrl),
                                    ),
                                  ),
                                ),
                                DataCell(Text(accessory.name)),
                                DataCell(Text(accessory.category)),
                                DataCell(Text(moneyFormat.format(accessory.salePrice))),
                                DataCell(Text('${accessory.stock}')),
                                DataCell(
                                  _StatusPill(
                                    label: accessory.stock > 0 ? 'Active' : 'Sold Out',
                                    success: accessory.stock > 0,
                                  ),
                                ),
                                DataCell(
                                  Row(
                                    children: [
                                      IconButton(
                                        onPressed: () => _showAccessoryDialog(
                                          context,
                                          accessory: accessory,
                                        ),
                                        icon: const Icon(Icons.edit_rounded, color: HarborColors.gold),
                                      ),
                                      IconButton(
                                        onPressed: () async {
                                          if (accessory.imagePublicId.isNotEmpty) {
                                            try {
                                              await _cloudinary.deleteImage(accessory.imagePublicId);
                                            } catch (_) {}
                                          }
                                          await _firestore.deleteAccessory(accessory.id);
                                        },
                                        icon: const Icon(Icons.delete_outline_rounded, color: HarborColors.danger),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class AdminCategoriesPage extends StatelessWidget {
  const AdminCategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();
    return Column(
      children: [
        _AdminHeader(
          title: 'Categories',
          action: '+ Add Category',
          onAction: () => _showCategoryDialog(context),
        ),
        Expanded(
          child: StreamBuilder<List<CategoryModel>>(
            stream: firestore.categoriesStream(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return ListView.separated(
                  itemBuilder: (_, _) => shimmerBox(height: 80),
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemCount: 6,
                );
              }
              final categories = snapshot.data!;
              if (categories.isEmpty) {
                return const EmptyState(
                  icon: Icons.category_outlined,
                  title: 'No categories',
                  message: 'Create product categories for the storefront.',
                );
              }
              return LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final double maxCrossAxisExtent = width < 560 ? 560 : 280;
                  final double childAspectRatio = width < 560 ? 2.2 : 1.55;
                  return GridView.builder(
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: maxCrossAxisExtent,
                      childAspectRatio: childAspectRatio,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: categories.length,
                    itemBuilder: (_, i) {
                      final category = categories[i];
                      return GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.laptop_mac_rounded,
                              color: HarborColors.gold,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              category.name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Expanded(
                              child: Text(
                                category.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () => _showCategoryDialog(
                                    context,
                                    category: category,
                                  ),
                                  icon: const Icon(Icons.edit_rounded),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      firestore.deleteCategory(category.id),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: HarborColors.danger,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class AdminOrdersPage extends StatelessWidget {
  const AdminOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();
    return Column(
      children: [
        const _AdminHeader(title: 'Orders'),
        Expanded(
          child: StreamBuilder<List<OrderModel>>(
            stream: firestore.ordersStream(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return ListView.separated(
                  itemBuilder: (_, _) => shimmerBox(height: 110),
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemCount: 5,
                );
              }
              final orders = snapshot.data!;
              if (orders.isEmpty) {
                return const EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No orders',
                  message: 'User checkout orders will appear here.',
                );
              }
              return ListView.separated(
                itemCount: orders.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final order = orders[i];
                  return GlassCard(
                    child: ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: Text(
                        '#${order.id.substring(0, 8).toUpperCase()} - ${order.customerName}',
                      ),
                      subtitle: Text(
                        '${order.email} • ${DateFormat.yMMMd().format(order.createdAt)}',
                      ),
                      trailing: _OrderStatusMenu(
                        status: order.status,
                        onChanged: (status) =>
                            firestore.updateOrderStatus(order.id, status),
                      ),
                      children: [
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isMobile = constraints.maxWidth < 550;
                            if (isMobile) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Address\n${order.address}\n${order.phone}',
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Summary\nSubtotal: ${moneyFormat.format(order.subtotal)}\nTax: ${moneyFormat.format(order.tax)}\nTotal: ${moneyFormat.format(order.total)}',
                                  ),
                                ],
                              );
                            }
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Address\n${order.address}\n${order.phone}',
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    'Summary\nSubtotal: ${moneyFormat.format(order.subtotal)}\nTax: ${moneyFormat.format(order.tax)}\nTotal: ${moneyFormat.format(order.total)}',
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        for (final item in order.items)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text('${item['name']}'),
                            trailing: Text(
                              '${item['quantity']} x ${moneyFormat.format(item['price'] ?? 0)}',
                            ),
                          ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class AdminUsersPage extends StatelessWidget {
  const AdminUsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();
    return Column(
      children: [
        const _AdminHeader(title: 'Customers'),
        Expanded(
          child: StreamBuilder<List<AppUser>>(
            stream: firestore.usersStream(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return ListView.separated(
                  itemBuilder: (_, _) => shimmerBox(height: 76),
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemCount: 6,
                );
              }
              final users = snapshot.data!;
              if (users.isEmpty) {
                return const EmptyState(
                  icon: Icons.people_outline_rounded,
                  title: 'No customers',
                  message: 'Registered users will appear here.',
                );
              }
              return ListView.separated(
                itemCount: users.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final user = users[i];
                  return GlassCard(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isMobile = constraints.maxWidth < 500;
                        if (isMobile) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const CircleAvatar(
                                    backgroundColor: HarborColors.gold,
                                    child: Icon(Icons.person_rounded, color: Colors.black),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          user.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Text(
                                          'Joined: ${DateFormat.yMMMd().format(user.createdAt)}',
                                          style: TextStyle(
                                            color: Colors.grey[400],
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '${user.email}\n${user.phone}\n${user.address}',
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          );
                        }
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const CircleAvatar(
                            backgroundColor: HarborColors.gold,
                            child: Icon(Icons.person_rounded, color: Colors.black),
                          ),
                          title: Text(user.name),
                          subtitle: Text(
                            '${user.email}\n${user.phone}\n${user.address}',
                          ),
                          trailing: Text(DateFormat.yMMMd().format(user.createdAt)),
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class AdminReviewsPage extends StatelessWidget {
  const AdminReviewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = FirestoreService();
    return Column(
      children: [
        const _AdminHeader(title: 'Reviews'),
        Expanded(
          child: StreamBuilder<List<ReviewModel>>(
            stream: firestore.reviewsStream(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return ListView.separated(
                  itemBuilder: (_, _) => shimmerBox(height: 84),
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemCount: 6,
                );
              }
              final reviews = snapshot.data!;
              if (reviews.isEmpty) {
                return const EmptyState(
                  icon: Icons.reviews_outlined,
                  title: 'No reviews',
                  message: 'Customer product reviews appear here.',
                );
              }
              return GlassCard(
                padding: EdgeInsets.zero,
                child: SizedBox(
                  width: double.infinity,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 760),
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('Customer')),
                          DataColumn(label: Text('Product')),
                          DataColumn(label: Text('Rating')),
                          DataColumn(label: Text('Review')),
                          DataColumn(label: Text('Status')),
                          DataColumn(label: Text('Action')),
                        ],
                        rows: [
                          for (final review in reviews)
                            DataRow(
                              cells: [
                                DataCell(Text(review.customerName)),
                                DataCell(Text(review.productName)),
                                DataCell(
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.star_rounded,
                                        color: HarborColors.gold,
                                        size: 16,
                                      ),
                                      Text(review.rating.toStringAsFixed(1)),
                                    ],
                                  ),
                                ),
                                DataCell(
                                  SizedBox(
                                    width: 280,
                                    child: Text(
                                      review.comment,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  _StatusPill(
                                    label: review.status,
                                    success: review.status == 'Approved',
                                  ),
                                ),
                                DataCell(
                                  Row(
                                    children: [
                                      IconButton(
                                        onPressed: () =>
                                            firestore.updateReviewStatus(
                                              review.id,
                                              'Approved',
                                            ),
                                        icon: const Icon(
                                          Icons.check_circle_outline_rounded,
                                          color: HarborColors.success,
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () =>
                                            firestore.updateReviewStatus(
                                              review.id,
                                              'Rejected',
                                            ),
                                        icon: const Icon(
                                          Icons.cancel_outlined,
                                          color: HarborColors.danger,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class AdminReportsPage extends StatelessWidget {
  const AdminReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final chartHeight = constraints.maxWidth < 720 ? 280.0 : 330.0;
        return ListView(
          children: [
            const _AdminHeader(title: 'Reports'),
            const SizedBox(height: 12),
            SizedBox(height: chartHeight, child: const _SalesChart()),
            const SizedBox(height: 14),
            SizedBox(height: chartHeight, child: const _BarReport()),
          ],
        );
      },
    );
  }
}

class AdminSettingsPage extends StatelessWidget {
  const AdminSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uploadReady =
        CloudinaryService.cloudName.isNotEmpty &&
        CloudinaryService.uploadPreset.isNotEmpty;
    final signedReady =
        CloudinaryService.apiKey.isNotEmpty &&
        CloudinaryService.apiSecret.isNotEmpty;
    return ListView(
      children: [
        const _AdminHeader(title: 'Settings'),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Cloudinary', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              _SettingRow(
                label: 'Cloud name',
                value: CloudinaryService.cloudName.isEmpty
                    ? 'Missing'
                    : CloudinaryService.cloudName,
              ),
              _SettingRow(
                label: 'Unsigned upload preset',
                value: uploadReady ? 'Configured' : 'Missing',
              ),
              _SettingRow(
                label: 'Signed delete credentials',
                value: signedReady ? 'Configured' : 'Missing',
              ),
              const Divider(color: HarborColors.border),
              const Text(
                'Pass values with --dart-define when running or building the app. Secure production apps should proxy signed Cloudinary operations through a trusted backend.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Firebase Collections',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
              ),
              SizedBox(height: 10),
              Text(
                'users, products, accessories, categories, orders, wishlist, cart, reviews, notifications',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

Future<void> _showProductDialog(
  BuildContext context, {
  Product? product,
}) async {
  await showDialog<void>(
    context: context,
    builder: (_) => _ProductDialog(product: product),
  );
}

class _ProductDialog extends StatefulWidget {
  const _ProductDialog({this.product});

  final Product? product;

  @override
  State<_ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<_ProductDialog> {
  final _firestore = FirestoreService();
  final _cloudinary = CloudinaryService();
  final _picker = ImagePicker();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _brand = TextEditingController();
  final _category = TextEditingController();
  final _price = TextEditingController();
  final _discount = TextEditingController();
  final _stock = TextEditingController();
  final _rating = TextEditingController();
  final _cpu = TextEditingController();
  final _ram = TextEditingController();
  final _storage = TextEditingController();
  XFile? _image;
  bool _saving = false;
  bool _uploading = false;
  String _uploadStatus = '';

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    if (product != null) {
      _name.text = product.name;
      _description.text = product.description;
      _brand.text = product.brand;
      _category.text = product.category;
      _price.text = product.price.toString();
      _discount.text = product.discount.toString();
      _stock.text = product.stock.toString();
      _rating.text = product.rating.toString();
      _cpu.text = product.specs['CPU'] ?? '';
      _ram.text = product.specs['RAM'] ?? '';
      _storage.text = product.specs['Storage'] ?? '';
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _description,
      _brand,
      _category,
      _price,
      _discount,
      _stock,
      _rating,
      _cpu,
      _ram,
      _storage,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pick({ImageSource source = ImageSource.gallery}) async {
    setState(() => _uploadStatus = '');
    try {
      final file = await _picker.pickImage(source: source, imageQuality: 92);
      if (!mounted) return;
      if (file != null) {
        setState(() => _image = file);
        showHarborSnack(context, 'Image selected.');
      }
    } catch (error) {
      if (mounted) {
        showHarborSnack(context, 'Unable to pick image: $error');
      }
    }
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _category.text.trim().isEmpty) {
      if (mounted) {
        showHarborSnack(context, 'Name and category are required.');
      }
      return;
    }
    setState(() {
      _saving = true;
      _uploadStatus = 'Saving product...';
    });
    try {
      var imageUrl = widget.product?.imageUrl ?? '';
      var publicId = widget.product?.imagePublicId ?? '';
      var imageUrls = widget.product?.imageUrls ?? <String>[];
      if (_image != null) {
        setState(() {
          _uploading = true;
          _uploadStatus = 'Uploading image to Cloudinary...';
        });
        final upload = publicId.isEmpty
            ? await _cloudinary.uploadImage(_image!)
            : await _cloudinary.updateImage(
                newImage: _image!,
                oldPublicId: publicId,
              );
        imageUrl = upload.secureUrl;
        publicId = upload.publicId;
        imageUrls = [upload.secureUrl];
        if (mounted) {
          setState(() {
            _uploading = false;
            _uploadStatus = 'Image uploaded successfully.';
          });
        }
      }
      final now = DateTime.now();
      await _firestore.upsertProduct(
        Product(
          id: widget.product?.id ?? '',
          name: _name.text.trim(),
          description: _description.text.trim(),
          brand: _brand.text.trim(),
          category: _category.text.trim(),
          price: double.tryParse(_price.text) ?? 0,
          discount: double.tryParse(_discount.text) ?? 0,
          stock: int.tryParse(_stock.text) ?? 0,
          rating: double.tryParse(_rating.text) ?? 0,
          imageUrl: imageUrl,
          imagePublicId: publicId,
          imageUrls: imageUrls,
          createdAt: widget.product?.createdAt ?? now,
          updatedAt: now,
          specs: {
            'CPU': _cpu.text.trim(),
            'RAM': _ram.text.trim(),
            'Storage': _storage.text.trim(),
          },
        ),
      );
      if (mounted) {
        showHarborSnack(context, 'Product saved successfully.');
        Navigator.pop(context);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _uploading = false;
          _uploadStatus = 'Upload failed.';
        });
      }
      if (mounted) {
        showHarborSnack(context, error.toString());
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final dialogWidth = width > 760 ? 720.0 : width - 40;

    return AlertDialog(
      backgroundColor: HarborColors.secondary,
      title: Text(widget.product == null ? 'Add Product' : 'Edit Product'),
      content: SizedBox(
        width: dialogWidth,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isTwoColumn = constraints.maxWidth > 600;
            final fieldWidth = isTwoColumn
                ? (constraints.maxWidth - 12) / 2
                : constraints.maxWidth;
            final fullWidth = constraints.maxWidth;

            return SingleChildScrollView(
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _DialogField(controller: _name, label: 'Name', width: fieldWidth),
                  _DialogField(controller: _brand, label: 'Brand', width: fieldWidth),
                  _DialogField(controller: _category, label: 'Category', width: fieldWidth),
                  _DialogField(controller: _price, label: 'Price', number: true, width: fieldWidth),
                  _DialogField(
                    controller: _discount,
                    label: 'Discount',
                    number: true,
                    width: fieldWidth,
                  ),
                  _DialogField(controller: _stock, label: 'Stock', number: true, width: fieldWidth),
                  _DialogField(controller: _rating, label: 'Rating', number: true, width: fieldWidth),
                  _DialogField(controller: _cpu, label: 'CPU', width: fieldWidth),
                  _DialogField(controller: _ram, label: 'RAM', width: fieldWidth),
                  _DialogField(controller: _storage, label: 'Storage', width: fieldWidth),
                  SizedBox(
                    width: fullWidth,
                    child: TextField(
                      controller: _description,
                      minLines: 3,
                      maxLines: 5,
                      decoration: const InputDecoration(labelText: 'Description'),
                    ),
                  ),
                  SizedBox(
                    width: fullWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _pick(source: ImageSource.gallery),
                                icon: const Icon(Icons.photo_library_outlined),
                                label: Text(
                                  _image == null
                                      ? 'Pick from Gallery'
                                      : _image!.name,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _pick(source: ImageSource.camera),
                                icon: const Icon(Icons.camera_alt_outlined),
                                label: const Text('Camera'),
                              ),
                            ),
                          ],
                        ),
                        if (_uploading) ...[
                          const SizedBox(height: 8),
                          const LinearProgressIndicator(color: HarborColors.gold),
                        ],
                        if (_uploadStatus.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            _uploadStatus,
                            style: const TextStyle(color: HarborColors.gold),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        _saving || _uploading
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(color: HarborColors.gold),
              )
            : FilledButton(onPressed: _save, child: const Text('Save Product')),
      ],
    );
  }
}

Future<void> _showAccessoryDialog(
  BuildContext context, {
  Accessory? accessory,
}) async {
  await showDialog<void>(
    context: context,
    builder: (_) => _AccessoryDialog(accessory: accessory),
  );
}

class _AccessoryDialog extends StatefulWidget {
  const _AccessoryDialog({this.accessory});

  final Accessory? accessory;

  @override
  State<_AccessoryDialog> createState() => _AccessoryDialogState();
}

class _AccessoryDialogState extends State<_AccessoryDialog> {
  final _firestore = FirestoreService();
  final _cloudinary = CloudinaryService();
  final _picker = ImagePicker();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _brand = TextEditingController();
  final _category = TextEditingController();
  final _price = TextEditingController();
  final _discount = TextEditingController();
  final _stock = TextEditingController();
  final _rating = TextEditingController();
  XFile? _image;
  bool _saving = false;
  bool _uploading = false;
  String _uploadStatus = '';

  @override
  void initState() {
    super.initState();
    final accessory = widget.accessory;
    if (accessory != null) {
      _name.text = accessory.name;
      _description.text = accessory.description;
      _brand.text = accessory.brand;
      _category.text = accessory.category;
      _price.text = accessory.price.toString();
      _discount.text = accessory.discount.toString();
      _stock.text = accessory.stock.toString();
      _rating.text = accessory.rating.toString();
    }
  }

  @override
  void dispose() {
    for (final controller in [_name, _description, _brand, _category, _price, _discount, _stock, _rating]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pick({ImageSource source = ImageSource.gallery}) async {
    setState(() => _uploadStatus = '');
    try {
      final file = await _picker.pickImage(source: source, imageQuality: 92);
      if (!mounted) return;
      if (file != null) {
        setState(() => _image = file);
        showHarborSnack(context, 'Image selected.');
      }
    } catch (error) {
      if (mounted) {
        showHarborSnack(context, 'Unable to pick image: $error');
      }
    }
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _category.text.trim().isEmpty) {
      if (mounted) {
        showHarborSnack(context, 'Name and category are required.');
      }
      return;
    }
    setState(() {
      _saving = true;
      _uploadStatus = 'Saving accessory...';
    });
    try {
      var imageUrl = widget.accessory?.imageUrl ?? '';
      var publicId = widget.accessory?.imagePublicId ?? '';
      var imageUrls = widget.accessory?.imageUrls ?? <String>[];
      if (_image != null) {
        setState(() {
          _uploading = true;
          _uploadStatus = 'Uploading image to Cloudinary...';
        });
        final upload = publicId.isEmpty
            ? await _cloudinary.uploadImage(_image!, folder: 'laptopharbor/accessories')
            : await _cloudinary.updateImage(newImage: _image!, oldPublicId: publicId, folder: 'laptopharbor/accessories');
        imageUrl = upload.secureUrl;
        publicId = upload.publicId;
        imageUrls = [upload.secureUrl];
        if (mounted) {
          setState(() {
            _uploading = false;
            _uploadStatus = 'Image uploaded successfully.';
          });
        }
      }
      final now = DateTime.now();
      await _firestore.upsertAccessory(
        Accessory(
          id: widget.accessory?.id ?? '',
          name: _name.text.trim(),
          description: _description.text.trim(),
          brand: _brand.text.trim(),
          category: _category.text.trim(),
          price: double.tryParse(_price.text) ?? 0,
          discount: double.tryParse(_discount.text) ?? 0,
          stock: int.tryParse(_stock.text) ?? 0,
          rating: double.tryParse(_rating.text) ?? 0,
          imageUrl: imageUrl,
          imagePublicId: publicId,
          imageUrls: imageUrls,
          createdAt: widget.accessory?.createdAt ?? now,
          updatedAt: now,
        ),
      );
      if (mounted) {
        showHarborSnack(context, 'Accessory saved successfully.');
        Navigator.pop(context);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _uploading = false;
          _uploadStatus = 'Upload failed.';
        });
      }
      if (mounted) {
        showHarborSnack(context, error.toString());
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final dialogWidth = width > 760 ? 720.0 : width - 40;
    return AlertDialog(
      backgroundColor: HarborColors.secondary,
      title: Text(widget.accessory == null ? 'Add Accessory' : 'Edit Accessory'),
      content: SizedBox(
        width: dialogWidth,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isTwoColumn = constraints.maxWidth > 600;
            final fieldWidth = isTwoColumn ? (constraints.maxWidth - 12) / 2 : constraints.maxWidth;
            final fullWidth = constraints.maxWidth;
            return SingleChildScrollView(
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _DialogField(controller: _name, label: 'Name', width: fieldWidth),
                  _DialogField(controller: _brand, label: 'Brand', width: fieldWidth),
                  _DialogField(controller: _category, label: 'Category', width: fieldWidth),
                  _DialogField(controller: _price, label: 'Price', number: true, width: fieldWidth),
                  _DialogField(controller: _discount, label: 'Discount', number: true, width: fieldWidth),
                  _DialogField(controller: _stock, label: 'Stock', number: true, width: fieldWidth),
                  _DialogField(controller: _rating, label: 'Rating', number: true, width: fieldWidth),
                  SizedBox(
                    width: fullWidth,
                    child: TextField(
                      controller: _description,
                      minLines: 3,
                      maxLines: 5,
                      decoration: const InputDecoration(labelText: 'Description'),
                    ),
                  ),
                  SizedBox(
                    width: fullWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _pick(source: ImageSource.gallery),
                                icon: const Icon(Icons.photo_library_outlined),
                                label: Text(_image == null ? 'Pick from Gallery' : _image!.name),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _pick(source: ImageSource.camera),
                                icon: const Icon(Icons.camera_alt_outlined),
                                label: const Text('Camera'),
                              ),
                            ),
                          ],
                        ),
                        if (_uploading) ...[
                          const SizedBox(height: 8),
                          const LinearProgressIndicator(color: HarborColors.gold),
                        ],
                        if (_uploadStatus.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(_uploadStatus, style: const TextStyle(color: HarborColors.gold)),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        _saving || _uploading
            ? const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(color: HarborColors.gold))
            : FilledButton(onPressed: _save, child: const Text('Save Accessory')),
      ],
    );
  }
}

Future<void> _showCategoryDialog(
  BuildContext context, {
  CategoryModel? category,
}) async {
  final firestore = FirestoreService();
  final name = TextEditingController(text: category?.name ?? '');
  final description = TextEditingController(text: category?.description ?? '');
  await showDialog<void>(
    context: context,
    builder: (context) {
      final width = MediaQuery.sizeOf(context).width;
      final dialogWidth = width > 460 ? 420.0 : width - 40;
      return AlertDialog(
        backgroundColor: HarborColors.secondary,
        title: Text(category == null ? 'Add Category' : 'Edit Category'),
        content: SizedBox(
          width: dialogWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: description,
                minLines: 3,
                maxLines: 5,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (!context.mounted) return;
              await firestore.upsertCategory(
                CategoryModel(
                  id: category?.id ?? '',
                  name: name.text.trim(),
                  icon: 'laptop_mac',
                  description: description.text.trim(),
                  createdAt: category?.createdAt ?? DateTime.now(),
                ),
              );
              if (!context.mounted) return;
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      );
    },
  );
  name.dispose();
  description.dispose();
}

class _AdminHeader extends StatelessWidget {
  const _AdminHeader({required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 520;
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: HarborColors.gold),
                    ),
                    if (action != null) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: GoldButton(
                          label: action!,
                          expanded: true,
                          icon: Icons.add_rounded,
                          onPressed: onAction,
                        ),
                      ),
                    ],
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: HarborColors.gold),
                      ),
                    ),
                    if (action != null)
                      GoldButton(
                        label: action!,
                        expanded: false,
                        icon: Icons.add_rounded,
                        onPressed: onAction,
                      ),
                  ],
                ),
        );
      },
    );
  }
}

class _AdminNavItem extends StatelessWidget {
  const _AdminNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.collapsed,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool collapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: selected ? HarborColors.gold : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: ListTile(
          dense: true,
          minLeadingWidth: collapsed ? 0 : null,
          contentPadding: collapsed
              ? const EdgeInsets.symmetric(horizontal: 12)
              : null,
          leading: Icon(icon, color: selected ? Colors.black : Colors.white),
          title: collapsed
              ? null
              : Text(
                  label,
                  style: TextStyle(
                    color: selected ? Colors.black : Colors.white,
                    fontWeight: selected ? FontWeight.w900 : FontWeight.w500,
                  ),
                ),
          onTap: onTap,
        ),
      ),
    );
  }
}

class _SalesChart extends StatelessWidget {
  const _SalesChart();

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sales Overview',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  getDrawingHorizontalLine: (_) =>
                      FlLine(color: Colors.white12, strokeWidth: 1),
                  getDrawingVerticalLine: (_) =>
                      FlLine(color: Colors.white10, strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: true, reservedSize: 44),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: true, reservedSize: 28),
                  ),
                  rightTitles: AxisTitles(),
                  topTitles: AxisTitles(),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    isCurved: true,
                    color: HarborColors.gold,
                    barWidth: 3,
                    dotData: FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: HarborColors.gold.withValues(alpha: .14),
                    ),
                    spots: const [
                      FlSpot(1, 10),
                      FlSpot(5, 17),
                      FlSpot(9, 13),
                      FlSpot(13, 26),
                      FlSpot(17, 16),
                      FlSpot(21, 34),
                      FlSpot(25, 25),
                      FlSpot(30, 36),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrdersDonut extends StatelessWidget {
  const _OrdersDonut();

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Orders Overview',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Expanded(
            child: PieChart(
              PieChartData(
                centerSpaceRadius: 54,
                sectionsSpace: 2,
                sections: [
                  PieChartSectionData(
                    value: 51,
                    color: HarborColors.gold,
                    title: '51%',
                  ),
                  PieChartSectionData(
                    value: 25,
                    color: Color(0xFFBFA65A),
                    title: '25%',
                  ),
                  PieChartSectionData(
                    value: 16,
                    color: Color(0xFF9E8D60),
                    title: '16%',
                  ),
                  PieChartSectionData(
                    value: 8,
                    color: HarborColors.danger,
                    title: '8%',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BarReport extends StatelessWidget {
  const _BarReport();

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: BarChart(
        BarChartData(
          gridData: FlGridData(show: true),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            rightTitles: AxisTitles(),
            topTitles: AxisTitles(),
          ),
          barGroups: [
            for (var i = 0; i < 12; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: (i * 4 + 12) % 40 + 8,
                    color: HarborColors.gold,
                    width: 16,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _TopProducts extends StatelessWidget {
  const _TopProducts({required this.firestore});

  final FirestoreService firestore;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Top Selling Products',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Expanded(
            child: StreamBuilder<List<Product>>(
              stream: firestore.featuredProductsStream(),
              builder: (context, snapshot) {
                final products = snapshot.data ?? const <Product>[];
                if (products.isEmpty) return const Text('No products yet.');
                return ListView(
                  children: [
                    for (final product in products.take(4))
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                            width: 42,
                            height: 42,
                            child: ImageTile(url: product.imageUrl),
                          ),
                        ),
                        title: Text(
                          product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text('${product.stock} in stock'),
                        trailing: Text(moneyFormat.format(product.salePrice)),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LatestOrders extends StatelessWidget {
  const _LatestOrders({required this.firestore});

  final FirestoreService firestore;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Recent Orders', style: Theme.of(context).textTheme.titleMedium),
          Expanded(
            child: StreamBuilder<List<OrderModel>>(
              stream: firestore.ordersStream(),
              builder: (context, snapshot) {
                final orders = snapshot.data ?? const <OrderModel>[];
                if (orders.isEmpty) {
                  return const Center(child: Text('No orders yet.'));
                }
                return ListView(
                  children: [
                    for (final order in orders.take(5))
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          '#${order.id.substring(0, 8).toUpperCase()}',
                        ),
                        subtitle: Text(order.customerName),
                        trailing: Text(
                          '${moneyFormat.format(order.total)}\n${order.status}',
                          textAlign: TextAlign.right,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentCustomers extends StatelessWidget {
  const _RecentCustomers({required this.firestore});

  final FirestoreService firestore;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Customers',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Expanded(
            child: StreamBuilder<List<AppUser>>(
              stream: firestore.usersStream(),
              builder: (context, snapshot) {
                final users = snapshot.data ?? const <AppUser>[];
                if (users.isEmpty) {
                  return const Center(child: Text('No customers yet.'));
                }
                return ListView(
                  children: [
                    for (final user in users.take(5))
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          backgroundColor: HarborColors.gold,
                          child: Icon(
                            Icons.person_rounded,
                            color: Colors.black,
                          ),
                        ),
                        title: Text(user.name),
                        subtitle: Text(user.email),
                        trailing: Text(
                          DateFormat.MMMd().format(user.createdAt),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderStatusMenu extends StatelessWidget {
  const _OrderStatusMenu({required this.status, required this.onChanged});

  final String status;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButton<String>(
      value: status,
      underline: const SizedBox.shrink(),
      items:
          [
                'Processing',
                'Shipped',
                'Out for Delivery',
                'Delivered',
                'Cancelled',
              ]
              .map(
                (status) =>
                    DropdownMenuItem(value: status, child: Text(status)),
              )
              .toList(),
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
    );
  }
}

class _FeaturedToggle extends StatefulWidget {
  const _FeaturedToggle({
    required this.isFeatured,
    required this.onChanged,
  });

  final bool isFeatured;
  final Future<void> Function(bool) onChanged;

  @override
  State<_FeaturedToggle> createState() => _FeaturedToggleState();
}

class _FeaturedToggleState extends State<_FeaturedToggle> with TickerProviderStateMixin {
  late bool _isFeatured;
  bool _isLoading = false;
  late AnimationController _scaleController;

  @override
  void initState() {
    super.initState();
    _isFeatured = widget.isFeatured;
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(_FeaturedToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isFeatured != widget.isFeatured) {
      _isFeatured = widget.isFeatured;
    }
  }

  Future<void> _toggleFeatured() async {
    setState(() => _isLoading = true);
    try {
      final newStatus = !_isFeatured;
      await widget.onChanged(newStatus);
      
      if (mounted) {
        setState(() => _isFeatured = newStatus);
        
        // Show success animation
        if (newStatus) {
          _scaleController.forward().then((_) {
            if (mounted) {
              showHarborSnack(
                context,
                '❤️ Laptop added to Featured successfully',
                icon: Icons.star_rounded,
              );
            }
          });
        } else {
          showHarborSnack(
            context,
            '⭐ Laptop removed from Featured',
            icon: Icons.star_outline_rounded,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        showHarborSnack(
          context,
          'Error updating featured status: $e',
          error: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        _scaleController.reset();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(HarborColors.gold),
        ),
      );
    }

    return ScaleTransition(
      scale: Tween<double>(begin: 1.0, end: 1.15).animate(
        CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
      ),
      child: IconButton(
        iconSize: 20,
        icon: Icon(
          _isFeatured ? Icons.star_rounded : Icons.star_outline_rounded,
          color: _isFeatured ? HarborColors.gold : Colors.white60,
        ),
        onPressed: _toggleFeatured,
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.success});

  final String label;
  final bool success;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: (success ? HarborColors.success : HarborColors.gold).withValues(
          alpha: .14,
        ),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: success ? HarborColors.success : HarborColors.gold,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: success ? HarborColors.success : HarborColors.gold,
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _DialogField extends StatelessWidget {
  const _DialogField({
    required this.controller,
    required this.label,
    required this.width,
    this.number = false,
  });

  final TextEditingController controller;
  final String label;
  final bool number;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width.clamp(0, 999999).toDouble(),
      child: TextField(
        controller: controller,
        keyboardType: number
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(
          value,
          style: const TextStyle(
            color: HarborColors.gold,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    ),
  );
}
