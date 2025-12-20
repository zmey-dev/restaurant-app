import 'package:flutter/material.dart';
import 'dart:async';
import '../models/order_model.dart' as order_model;
import '../models/branch_model.dart';
import '../services/branch_service.dart';
import 'kitchen_service.dart';
import 'widgets/kitchen_order_card.dart';
import 'widgets/kitchen_stats_header.dart';
import 'widgets/order_detail_sheet.dart';

class KitchenPage extends StatefulWidget {
  const KitchenPage({super.key});

  @override
  State<KitchenPage> createState() => _KitchenPageState();
}

class _KitchenPageState extends State<KitchenPage> with SingleTickerProviderStateMixin {
  final KitchenService _kitchenService = KitchenService();
  final BranchService _branchService = BranchService();
  late TabController _tabController;
  List<order_model.Order> _allOrders = [];
  Map<String, int> _orderCounts = {
    'pending': 0,
    'confirmed': 0,
    'preparing': 0,
    'ready': 0,
    'total': 0,
  };
  int _todayCompleted = 0;
  bool _isLoading = true;
  StreamSubscription? _ordersSubscription;
  StreamSubscription? _countsSubscription;
  StreamSubscription? _completedSubscription;

  // Branch selection
  List<Branch> _branches = [];
  String? _selectedBranchId;
  StreamSubscription? _branchesSubscription;

  // Timer for refreshing time displays
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadBranches();
    _setupStreams();
    _startRefreshTimer();
  }

  void _loadBranches() {
    _branchesSubscription = _branchService.getBranches().listen((branches) {
      if (mounted) {
        setState(() {
          _branches = branches;
          // Select first branch by default if none selected
          if (_selectedBranchId == null && branches.isNotEmpty) {
            _selectedBranchId = branches.first.id;
          }
        });
      }
    });
  }

  void _startRefreshTimer() {
    // Refresh every 30 seconds to update time displays
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  void _setupStreams() {
    // Listen to all active orders
    _ordersSubscription = _kitchenService.getAllKitchenOrdersStream().listen(
      (orders) {
        if (mounted) {
          setState(() {
            _allOrders = orders;
            _isLoading = false;
          });
        }
      },
      onError: (error) {
        print('Error loading orders: $error');
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      },
    );

    // Listen to order counts
    _countsSubscription = _kitchenService.getOrderCountsStream().listen(
      (counts) {
        if (mounted) {
          setState(() {
            _orderCounts = counts;
          });
        }
      },
    );

    // Listen to today's completed orders
    _completedSubscription = _kitchenService.getTodayCompletedOrdersStream().listen(
      (count) {
        if (mounted) {
          setState(() {
            _todayCompleted = count;
          });
        }
      },
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _ordersSubscription?.cancel();
    _countsSubscription?.cancel();
    _completedSubscription?.cancel();
    _branchesSubscription?.cancel();
    _refreshTimer?.cancel();
    super.dispose();
  }

  List<order_model.Order> _getOrdersByTab(int tabIndex) {
    // Filter by branch if selected
    var filteredOrders = _allOrders;
    if (_selectedBranchId != null) {
      filteredOrders = _allOrders.where((o) => o.branchId == _selectedBranchId).toList();
    }

    switch (tabIndex) {
      case 0: // All active
        return filteredOrders.where((o) =>
          o.status == 'pending' || o.status == 'confirmed' || o.status == 'preparing'
        ).toList();
      case 1: // Pending/Confirmed (new orders)
        return filteredOrders.where((o) =>
          o.status == 'pending' || o.status == 'confirmed'
        ).toList();
      case 2: // Preparing
        return filteredOrders.where((o) => o.status == 'preparing').toList();
      case 3: // Ready
        return filteredOrders.where((o) => o.status == 'ready').toList();
      default:
        return filteredOrders;
    }
  }

  void _showOrderDetail(order_model.Order order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => OrderDetailSheet(
        order: order,
        onStatusUpdate: () {
          Navigator.pop(context);
        },
      ),
    );
  }

  Future<void> _handleStartPreparing(order_model.Order order) async {
    try {
      await _kitchenService.startPreparing(order.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Pedido #${order.id.substring(order.id.length - 6).toUpperCase()} en preparación'),
            backgroundColor: const Color(0xFF5E8A75),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _handleMarkReady(order_model.Order order) async {
    try {
      await _kitchenService.markAsReady(order.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('¡Pedido #${order.id.substring(order.id.length - 6).toUpperCase()} listo!'),
            backgroundColor: const Color(0xFF4CAF50),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _handleMarkDelivered(order_model.Order order) async {
    try {
      await _kitchenService.markAsDelivered(order.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('¡Pedido #${order.id.substring(order.id.length - 6).toUpperCase()} completado!'),
            backgroundColor: const Color(0xFF2196F3),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            // Header with stats
            KitchenStatsHeader(
              orderCounts: _orderCounts,
              todayCompleted: _todayCompleted,
              onLogout: () {
                Navigator.of(context).pushReplacementNamed('/login');
              },
            ),

            // Branch selector
            if (_branches.isNotEmpty)
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.store,
                      color: Color(0xFF5E8A75),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Sucursal:',
                      style: TextStyle(
                        color: Color(0xFF2B475C),
                        fontSize: 14,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE0E0E0)),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedBranchId,
                            isExpanded: true,
                            icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF5E8A75)),
                            style: const TextStyle(
                              color: Color(0xFF2B475C),
                              fontSize: 14,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w500,
                            ),
                            items: [
                              const DropdownMenuItem<String>(
                                value: null,
                                child: Text('Todas las sucursales'),
                              ),
                              ..._branches.map((branch) => DropdownMenuItem<String>(
                                value: branch.id,
                                child: Text(branch.name),
                              )),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedBranchId = value;
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Tab bar
            Container(
              color: Colors.white,
              child: TabBar(
                controller: _tabController,
                labelColor: const Color(0xFF5E8A75),
                unselectedLabelColor: const Color(0xFF9E9E9E),
                indicatorColor: const Color(0xFF5E8A75),
                indicatorWeight: 3,
                labelStyle: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                ),
                tabs: [
                  _buildTab('Todos', _orderCounts['pending']! + _orderCounts['confirmed']! + _orderCounts['preparing']!),
                  _buildTab('Nuevos', _orderCounts['pending']! + _orderCounts['confirmed']!),
                  _buildTab('Preparando', _orderCounts['preparing']!),
                  _buildTab('Listos', _orderCounts['ready']!),
                ],
              ),
            ),

            // Order list
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF5E8A75),
                      ),
                    )
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _buildOrderList(0),
                        _buildOrderList(1),
                        _buildOrderList(2),
                        _buildOrderList(3),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(String label, int count) {
    return Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label),
          if (count > 0) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF5E8A75),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOrderList(int tabIndex) {
    final orders = _getOrdersByTab(tabIndex);

    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              tabIndex == 3 ? Icons.check_circle_outline : Icons.restaurant_menu,
              size: 64,
              color: const Color(0xFFE0E0E0),
            ),
            const SizedBox(height: 16),
            Text(
              tabIndex == 3
                  ? 'No hay pedidos listos aún'
                  : 'No hay pedidos en espera',
              style: const TextStyle(
                color: Color(0xFF9E9E9E),
                fontSize: 16,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              tabIndex == 3
                  ? 'Los pedidos completados aparecerán aquí'
                  : 'Los nuevos pedidos aparecerán automáticamente',
              style: const TextStyle(
                color: Color(0xFFBDBDBD),
                fontSize: 13,
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        // Force UI refresh
        setState(() {});
      },
      color: const Color(0xFF5E8A75),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          return KitchenOrderCard(
            order: order,
            onTap: () => _showOrderDetail(order),
            onStartPreparing: order.status == 'pending' || order.status == 'confirmed'
                ? () => _handleStartPreparing(order)
                : null,
            onMarkReady: order.status == 'preparing'
                ? () => _handleMarkReady(order)
                : null,
            onMarkDelivered: order.status == 'ready'
                ? () => _handleMarkDelivered(order)
                : null,
          );
        },
      ),
    );
  }
}
