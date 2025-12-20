import 'package:flutter/material.dart';
import 'dart:async';
import 'services/admin_service.dart';
import 'widgets/admin_stats_card.dart';
import 'widgets/admin_nav_rail.dart';
import 'widgets/revenue_chart_widget.dart';
import 'widgets/recent_orders_widget.dart';
import 'widgets/top_items_widget.dart';
import 'pages/admin_orders_page.dart';
import 'pages/admin_users_page.dart';
import 'pages/admin_menu_page.dart';
import 'pages/admin_branches_page.dart';
import 'pages/admin_reports_page.dart';
import 'pages/admin_promotions_page.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  final AdminService _adminService = AdminService();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  Map<String, dynamic> _todayStats = {};
  List<Map<String, dynamic>> _weeklyData = [];
  Map<String, int> _orderTypeDistribution = {};
  bool _isLoading = true;
  StreamSubscription? _statsSubscription;

  @override
  void initState() {
    super.initState();
    _loadData();
    _setupStreams();
  }

  void _setupStreams() {
    _statsSubscription = _adminService.getTodayStatsStream().listen((stats) {
      if (mounted) {
        setState(() {
          _todayStats = stats;
        });
      }
    });
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final weeklyData = await _adminService.getWeeklyRevenueData();
      final orderTypes = await _adminService.getOrderTypeDistribution();

      if (mounted) {
        setState(() {
          _weeklyData = weeklyData;
          _orderTypeDistribution = orderTypes;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _statsSubscription?.cancel();
    super.dispose();
  }

  bool _isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 800;
  }

  bool _isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= 800 && width < 1200;
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = _isMobile(context);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFF1A1D29),
      appBar: isMobile ? _buildMobileAppBar() : null,
      drawer: isMobile ? _buildDrawer() : null,
      body: isMobile
          ? _buildContent()
          : Row(
              children: [
                // Navigation Rail for desktop
                AdminNavRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) {
                    setState(() => _selectedIndex = index);
                  },
                  onLogout: () {
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                ),

                // Main Content
                Expanded(
                  child: _buildContent(),
                ),
              ],
            ),
    );
  }

  PreferredSizeWidget _buildMobileAppBar() {
    final titles = [
      'Dashboard',
      'Pedidos',
      'Usuarios',
      'Menu',
      'Sucursales',
      'Reportes',
      'Promociones',
    ];

    return AppBar(
      backgroundColor: const Color(0xFF252836),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.menu_rounded, color: Colors.white),
        onPressed: () {
          _scaffoldKey.currentState?.openDrawer();
        },
      ),
      title: Text(
        titles[_selectedIndex],
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh_rounded, color: Colors.white),
          onPressed: _loadData,
        ),
      ],
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: const Color(0xFF252836),
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Logo
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF6C63FF),
                    Color(0xFF4834DF),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6C63FF).withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.restaurant_menu_rounded,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Admin Panel',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),
            const Divider(color: Colors.white12),
            const SizedBox(height: 12),

            // Navigation Items
            _buildDrawerItem(
              index: 0,
              icon: Icons.dashboard_rounded,
              label: 'Dashboard',
            ),
            _buildDrawerItem(
              index: 1,
              icon: Icons.receipt_long_rounded,
              label: 'Pedidos',
            ),
            _buildDrawerItem(
              index: 2,
              icon: Icons.people_rounded,
              label: 'Usuarios',
            ),
            _buildDrawerItem(
              index: 3,
              icon: Icons.restaurant_menu_rounded,
              label: 'Menu',
            ),
            _buildDrawerItem(
              index: 4,
              icon: Icons.store_rounded,
              label: 'Sucursales',
            ),
            _buildDrawerItem(
              index: 5,
              icon: Icons.analytics_rounded,
              label: 'Reportes',
            ),
            _buildDrawerItem(
              index: 6,
              icon: Icons.local_offer_rounded,
              label: 'Promociones',
            ),

            const Spacer(),

            // Logout Button
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                  icon: const Icon(Icons.logout_rounded, size: 20),
                  label: const Text(
                    'Cerrar Sesion',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE53935).withValues(alpha: 0.2),
                    foregroundColor: const Color(0xFFE53935),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: const Color(0xFFE53935).withValues(alpha: 0.3),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isSelected = _selectedIndex == index;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        onTap: () {
          setState(() => _selectedIndex = index);
          Navigator.pop(context); // Close drawer
        },
        leading: Icon(
          icon,
          color: isSelected
              ? const Color(0xFF6C63FF)
              : Colors.white.withValues(alpha: 0.6),
          size: 24,
        ),
        title: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? const Color(0xFF6C63FF)
                : Colors.white.withValues(alpha: 0.8),
            fontSize: 15,
            fontFamily: 'Poppins',
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        selected: isSelected,
        selectedTileColor: const Color(0xFF6C63FF).withValues(alpha: 0.15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildContent() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboard();
      case 1:
        return const AdminOrdersPage();
      case 2:
        return const AdminUsersPage();
      case 3:
        return const AdminMenuPage();
      case 4:
        return const AdminBranchesPage();
      case 5:
        return const AdminReportsPage();
      case 6:
        return const AdminPromotionsPage();
      default:
        return _buildDashboard();
    }
  }

  Widget _buildDashboard() {
    final isMobile = _isMobile(context);
    final isTablet = _isTablet(context);

    return RefreshIndicator(
      onRefresh: _loadData,
      color: const Color(0xFF6C63FF),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(isMobile ? 16 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header (hide on mobile since we have AppBar)
            if (!isMobile) _buildHeader(),
            if (!isMobile) const SizedBox(height: 28),

            // Stats Cards
            _buildStatsSection(isMobile, isTablet),
            const SizedBox(height: 28),

            // Charts Row
            _buildChartsSection(isMobile, isTablet),
            const SizedBox(height: 28),

            // Bottom Section
            _buildBottomSection(isMobile, isTablet),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final now = DateTime.now();
    final greeting = now.hour < 12
        ? 'Buenos dias'
        : now.hour < 18
            ? 'Buenas tardes'
            : 'Buenas noches';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              greeting,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 14,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Panel de Administracion',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        Row(
          children: [
            // Refresh button
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF252836),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                onPressed: _loadData,
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: Colors.white,
                  size: 22,
                ),
                tooltip: 'Actualizar datos',
              ),
            ),
            const SizedBox(width: 12),
            // Date display
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF252836),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.1),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today_rounded,
                    color: Color(0xFF6C63FF),
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${now.day}/${now.month}/${now.year}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsSection(bool isMobile, bool isTablet) {
    final stats = [
      AdminStatsCard(
        title: isMobile ? 'Ingresos' : 'Ingresos de Hoy',
        value: '\$${(_todayStats['todayRevenue'] ?? 0.0).toStringAsFixed(2)}',
        icon: Icons.attach_money_rounded,
        iconColor: const Color(0xFF4CAF50),
        trend: '+12.5%',
        trendUp: true,
      ),
      AdminStatsCard(
        title: isMobile ? 'Pedidos' : 'Pedidos de Hoy',
        value: '${_todayStats['todayOrders'] ?? 0}',
        icon: Icons.receipt_long_rounded,
        iconColor: const Color(0xFF2196F3),
        trend: '+8.3%',
        trendUp: true,
      ),
      AdminStatsCard(
        title: isMobile ? 'Activos' : 'Pedidos Activos',
        value: '${_todayStats['activeOrders'] ?? 0}',
        icon: Icons.pending_actions_rounded,
        iconColor: const Color(0xFFFF9800),
        subtitle: isMobile ? null : '${_todayStats['preparingOrders'] ?? 0} en preparacion',
      ),
      AdminStatsCard(
        title: isMobile ? 'Completados' : 'Completados Hoy',
        value: '${_todayStats['completedOrders'] ?? 0}',
        icon: Icons.check_circle_rounded,
        iconColor: const Color(0xFF9C27B0),
        subtitle: isMobile ? null : '${_todayStats['cancelledOrders'] ?? 0} cancelados',
      ),
    ];

    if (isMobile) {
      // 2x2 Grid for mobile with better aspect ratio
      final screenWidth = MediaQuery.of(context).size.width;
      final cardWidth = (screenWidth - 32 - 10) / 2; // padding (16*2) + spacing
      final cardHeight = cardWidth * 0.9;

      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: cardWidth / cardHeight,
        ),
        itemCount: stats.length,
        itemBuilder: (context, index) => stats[index],
      );
    } else if (isTablet) {
      // 2x2 Grid for tablet
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 2.5,
        ),
        itemCount: stats.length,
        itemBuilder: (context, index) => stats[index],
      );
    }

    // Row for desktop
    return Row(
      children: stats.map((stat) {
        final index = stats.indexOf(stat);
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              left: index == 0 ? 0 : 8,
              right: index == stats.length - 1 ? 0 : 8,
            ),
            child: stat,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildChartsSection(bool isMobile, bool isTablet) {
    if (isMobile || isTablet) {
      // Stack vertically for mobile/tablet
      return Column(
        children: [
          RevenueChartWidget(
            weeklyData: _weeklyData,
            isLoading: _isLoading,
          ),
          const SizedBox(height: 20),
          _buildOrderTypeCard(),
        ],
      );
    }

    // Side by side for desktop
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Revenue Chart
        Expanded(
          flex: 2,
          child: RevenueChartWidget(
            weeklyData: _weeklyData,
            isLoading: _isLoading,
          ),
        ),
        const SizedBox(width: 20),
        // Order Type Distribution
        Expanded(
          flex: 1,
          child: _buildOrderTypeCard(),
        ),
      ],
    );
  }

  Widget _buildOrderTypeCard() {
    final isMobile = _isMobile(context);
    final total = (_orderTypeDistribution['pickup'] ?? 0) +
        (_orderTypeDistribution['delivery'] ?? 0) +
        (_orderTypeDistribution['mesa'] ?? 0);

    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: const Color(0xFF252836),
        borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(isMobile ? 8 : 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF6C63FF).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
                ),
                child: Icon(
                  Icons.pie_chart_rounded,
                  color: const Color(0xFF6C63FF),
                  size: isMobile ? 18 : 22,
                ),
              ),
              SizedBox(width: isMobile ? 10 : 12),
              Expanded(
                child: Text(
                  'Tipo de Pedidos',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isMobile ? 14 : 16,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: isMobile ? 16 : 24),
          _buildOrderTypeItem(
            'Pickup',
            _orderTypeDistribution['pickup'] ?? 0,
            total,
            Icons.shopping_bag_outlined,
            const Color(0xFF4CAF50),
            isMobile,
          ),
          SizedBox(height: isMobile ? 12 : 16),
          _buildOrderTypeItem(
            'Delivery',
            _orderTypeDistribution['delivery'] ?? 0,
            total,
            Icons.delivery_dining,
            const Color(0xFF2196F3),
            isMobile,
          ),
          SizedBox(height: isMobile ? 12 : 16),
          _buildOrderTypeItem(
            'Mesa',
            _orderTypeDistribution['mesa'] ?? 0,
            total,
            Icons.table_restaurant,
            const Color(0xFFFF9800),
            isMobile,
          ),
        ],
      ),
    );
  }

  Widget _buildOrderTypeItem(
    String label,
    int count,
    int total,
    IconData icon,
    Color color,
    bool isMobile,
  ) {
    final percentage = total > 0 ? (count / total * 100) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: isMobile ? 16 : 18),
                SizedBox(width: isMobile ? 6 : 8),
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: isMobile ? 12 : 13,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            Text(
              '$count (${percentage.toStringAsFixed(1)}%)',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: isMobile ? 11 : 12,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        SizedBox(height: isMobile ? 6 : 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: percentage / 100,
            backgroundColor: Colors.white.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: isMobile ? 5 : 6,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomSection(bool isMobile, bool isTablet) {
    if (isMobile || isTablet) {
      // Stack vertically for mobile/tablet
      return Column(
        children: [
          RecentOrdersWidget(
            onViewAll: () {
              setState(() => _selectedIndex = 1);
            },
          ),
          const SizedBox(height: 20),
          const TopItemsWidget(),
        ],
      );
    }

    // Side by side for desktop
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Recent Orders
        Expanded(
          flex: 2,
          child: RecentOrdersWidget(
            onViewAll: () {
              setState(() => _selectedIndex = 1);
            },
          ),
        ),
        const SizedBox(width: 20),
        // Top Items
        const Expanded(
          flex: 1,
          child: TopItemsWidget(),
        ),
      ],
    );
  }
}
