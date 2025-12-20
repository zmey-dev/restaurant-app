import 'package:flutter/material.dart';
import 'dart:async';
import '../../models/order_model.dart' as order_model;
import '../services/admin_service.dart';

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});

  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage>
    with SingleTickerProviderStateMixin {
  final AdminService _adminService = AdminService();
  late TabController _tabController;
  StreamSubscription? _subscription;
  List<order_model.Order> _allOrders = [];
  String _selectedOrderType = '';
  String _searchQuery = '';

  final List<Map<String, dynamic>> _statusTabs = [
    {'status': '', 'label': 'Todos', 'icon': Icons.list_alt_rounded},
    {'status': 'pending', 'label': 'Pendientes', 'icon': Icons.schedule_rounded},
    {'status': 'confirmed', 'label': 'Confirmados', 'icon': Icons.check_circle_outline},
    {'status': 'preparing', 'label': 'Preparando', 'icon': Icons.restaurant_rounded},
    {'status': 'ready', 'label': 'Listos', 'icon': Icons.done_all_rounded},
    {'status': 'delivered', 'label': 'Entregados', 'icon': Icons.local_shipping_rounded},
    {'status': 'cancelled', 'label': 'Cancelados', 'icon': Icons.cancel_outlined},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _statusTabs.length, vsync: this);
    _tabController.addListener(_onTabChanged);
    _setupOrdersStream();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    _setupOrdersStream();
  }

  void _setupOrdersStream() {
    _subscription?.cancel();
    final status = _statusTabs[_tabController.index]['status'] as String;

    _subscription = _adminService
        .getAllOrdersStream(
      status: status.isEmpty ? null : status,
      orderType: _selectedOrderType.isEmpty ? null : _selectedOrderType,
    )
        .listen((orders) {
      if (mounted) {
        setState(() {
          _allOrders = orders;
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _subscription?.cancel();
    super.dispose();
  }

  List<order_model.Order> get _filteredOrders {
    if (_searchQuery.isEmpty) return _allOrders;
    return _allOrders.where((order) {
      final id = order.id.toLowerCase();
      final query = _searchQuery.toLowerCase();
      return id.contains(query);
    }).toList();
  }

  bool _isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 800;
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = _isMobile(context);
    final padding = isMobile ? 16.0 : 24.0;

    return Padding(
      padding: EdgeInsets.all(padding),
      child: Column(
        children: [
          // Header
          _buildHeader(isMobile),
          SizedBox(height: isMobile ? 16 : 20),
          // Filters
          _buildFilters(isMobile),
          SizedBox(height: isMobile ? 12 : 16),
          // Tab Bar
          _buildTabBar(isMobile),
          SizedBox(height: isMobile ? 16 : 20),
          // Orders List
          Expanded(
            child: _buildOrdersList(isMobile),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6C63FF).withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Gestion de Pedidos',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${_allOrders.length} pedidos',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 12,
                        fontFamily: 'Poppins',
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

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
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
            Icons.receipt_long_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Gestion de Pedidos',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_allOrders.length} pedidos encontrados',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 14,
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilters(bool isMobile) {
    if (isMobile) {
      return Column(
        children: [
          // Search
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF252836),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              style: const TextStyle(
                color: Colors.white,
                fontFamily: 'Poppins',
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: 'Buscar por ID...',
                hintStyle: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontFamily: 'Poppins',
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: Colors.white.withValues(alpha: 0.4),
                  size: 20,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Order Type Filter
          Container(
            height: 48,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF252836),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedOrderType,
                dropdownColor: const Color(0xFF252836),
                isExpanded: true,
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'Poppins',
                  fontSize: 14,
                ),
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Colors.white.withValues(alpha: 0.6),
                ),
                items: const [
                  DropdownMenuItem(value: '', child: Text('Todos los tipos')),
                  DropdownMenuItem(value: 'pickup', child: Text('Pickup')),
                  DropdownMenuItem(value: 'delivery', child: Text('Delivery')),
                  DropdownMenuItem(value: 'mesa', child: Text('Mesa')),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedOrderType = value ?? '';
                  });
                  _setupOrdersStream();
                },
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        // Search
        Expanded(
          flex: 2,
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFF252836),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              style: const TextStyle(
                color: Colors.white,
                fontFamily: 'Poppins',
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: 'Buscar por ID de pedido...',
                hintStyle: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontFamily: 'Poppins',
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: Colors.white.withValues(alpha: 0.4),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Order Type Filter
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF252836),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedOrderType,
              dropdownColor: const Color(0xFF252836),
              style: const TextStyle(
                color: Colors.white,
                fontFamily: 'Poppins',
                fontSize: 14,
              ),
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.white.withValues(alpha: 0.6),
              ),
              items: const [
                DropdownMenuItem(value: '', child: Text('Todos los tipos')),
                DropdownMenuItem(value: 'pickup', child: Text('Pickup')),
                DropdownMenuItem(value: 'delivery', child: Text('Delivery')),
                DropdownMenuItem(value: 'mesa', child: Text('Mesa')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedOrderType = value ?? '';
                });
                _setupOrdersStream();
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar(bool isMobile) {
    return Container(
      height: isMobile ? 44 : 50,
      decoration: BoxDecoration(
        color: const Color(0xFF252836),
        borderRadius: BorderRadius.circular(isMobile ? 12 : 14),
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          color: const Color(0xFF6C63FF),
          borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white.withValues(alpha: 0.5),
        labelStyle: TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
          fontSize: isMobile ? 11 : 13,
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w500,
          fontSize: isMobile ? 11 : 13,
        ),
        tabAlignment: TabAlignment.start,
        padding: const EdgeInsets.all(4),
        tabs: _statusTabs.map((tab) {
          return Tab(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: isMobile ? 8 : 12),
              child: isMobile
                  ? Icon(tab['icon'] as IconData, size: 18)
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(tab['icon'] as IconData, size: 18),
                        const SizedBox(width: 8),
                        Text(tab['label'] as String),
                      ],
                    ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildOrdersList(bool isMobile) {
    final orders = _filteredOrders;

    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_rounded,
              color: Colors.white.withValues(alpha: 0.3),
              size: isMobile ? 48 : 64,
            ),
            const SizedBox(height: 16),
            Text(
              'No se encontraron pedidos',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: isMobile ? 14 : 16,
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: orders.length,
      padding: const EdgeInsets.only(bottom: 20),
      itemBuilder: (context, index) {
        return _buildOrderCard(orders[index], isMobile);
      },
    );
  }

  Widget _buildOrderCard(order_model.Order order, bool isMobile) {
    final shortId = order.id.length > 8
        ? order.id.substring(order.id.length - 8).toUpperCase()
        : order.id.toUpperCase();

    return Container(
      margin: EdgeInsets.only(bottom: isMobile ? 10 : 12),
      decoration: BoxDecoration(
        color: const Color(0xFF252836),
        borderRadius: BorderRadius.circular(isMobile ? 14 : 16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(isMobile ? 14 : 16),
          onTap: () => _showOrderDetails(order),
          child: Padding(
            padding: EdgeInsets.all(isMobile ? 14 : 20),
            child: Column(
              children: [
                // Header Row
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(isMobile ? 10 : 12),
                      decoration: BoxDecoration(
                        color: _getOrderTypeColor(order.orderType)
                            .withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
                      ),
                      child: Icon(
                        _getOrderTypeIcon(order.orderType),
                        color: _getOrderTypeColor(order.orderType),
                        size: isMobile ? 20 : 24,
                      ),
                    ),
                    SizedBox(width: isMobile ? 12 : 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '#$shortId',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isMobile ? 14 : 16,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatDateTime(order.createdAt),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.5),
                              fontSize: isMobile ? 11 : 13,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildStatusBadge(order.status, isMobile),
                  ],
                ),
                SizedBox(height: isMobile ? 12 : 16),
                // Divider
                Container(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.1),
                ),
                SizedBox(height: isMobile ? 12 : 16),
                // Details Row
                if (isMobile)
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              _buildInfoChip(
                                Icons.restaurant_menu_rounded,
                                '${order.items.length} items',
                                isMobile,
                              ),
                              const SizedBox(width: 8),
                              _buildInfoChip(
                                _getOrderTypeIcon(order.orderType),
                                _getOrderTypeLabel(order.orderType),
                                isMobile,
                              ),
                            ],
                          ),
                          Text(
                            '\$${order.totalAmount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Color(0xFF4ECDC4),
                              fontSize: 16,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Action Buttons for mobile
                      Row(
                        children: [
                          Expanded(
                            child: _buildActionButton(
                              'Ver',
                              Icons.visibility_rounded,
                              const Color(0xFF6C63FF),
                              () => _showOrderDetails(order),
                              isMobile: true,
                            ),
                          ),
                          if (_canUpdateStatus(order.status)) ...[
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildActionButton(
                                _getNextStatusLabel(order.status),
                                _getNextStatusIcon(order.status),
                                const Color(0xFF4CAF50),
                                () => _updateOrderStatus(order),
                                isMobile: true,
                              ),
                            ),
                          ],
                          if (order.status != 'cancelled' &&
                              order.status != 'delivered') ...[
                            const SizedBox(width: 8),
                            _buildActionButton(
                              '',
                              Icons.cancel_outlined,
                              const Color(0xFFE53935),
                              () => _cancelOrder(order),
                              isSmall: true,
                              isMobile: true,
                            ),
                          ],
                        ],
                      ),
                    ],
                  )
                else
                  Column(
                    children: [
                      Row(
                        children: [
                          _buildInfoChip(
                            Icons.restaurant_menu_rounded,
                            '${order.items.length} items',
                            isMobile,
                          ),
                          const SizedBox(width: 12),
                          _buildInfoChip(
                            _getOrderTypeIcon(order.orderType),
                            _getOrderTypeLabel(order.orderType),
                            isMobile,
                          ),
                          const Spacer(),
                          Text(
                            '\$${order.totalAmount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Color(0xFF4ECDC4),
                              fontSize: 20,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: _buildActionButton(
                              'Ver Detalles',
                              Icons.visibility_rounded,
                              const Color(0xFF6C63FF),
                              () => _showOrderDetails(order),
                            ),
                          ),
                          const SizedBox(width: 12),
                          if (_canUpdateStatus(order.status))
                            Expanded(
                              child: _buildActionButton(
                                _getNextStatusLabel(order.status),
                                _getNextStatusIcon(order.status),
                                const Color(0xFF4CAF50),
                                () => _updateOrderStatus(order),
                              ),
                            ),
                          if (order.status != 'cancelled' &&
                              order.status != 'delivered') ...[
                            const SizedBox(width: 12),
                            _buildActionButton(
                              'Cancelar',
                              Icons.cancel_outlined,
                              const Color(0xFFE53935),
                              () => _cancelOrder(order),
                              isSmall: true,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 10 : 12,
        vertical: isMobile ? 5 : 6,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D29),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: Colors.white.withValues(alpha: 0.6),
            size: isMobile ? 14 : 16,
          ),
          SizedBox(width: isMobile ? 4 : 6),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: isMobile ? 11 : 12,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap, {
    bool isSmall = false,
    bool isMobile = false,
  }) {
    return Material(
      color: color.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(isMobile ? 8 : 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(isMobile ? 8 : 10),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: isSmall ? (isMobile ? 10 : 12) : (isMobile ? 12 : 16),
            vertical: isMobile ? 8 : 10,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: isSmall ? MainAxisSize.min : MainAxisSize.max,
            children: [
              Icon(icon, color: color, size: isMobile ? 16 : 18),
              if (!isSmall && label.isNotEmpty) ...[
                SizedBox(width: isMobile ? 6 : 8),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: isMobile ? 11 : 13,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status, bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 10 : 14,
        vertical: isMobile ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _getStatusLabel(status),
        style: TextStyle(
          color: _getStatusColor(status),
          fontSize: isMobile ? 10 : 12,
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _showOrderDetails(order_model.Order order) {
    final isMobile = _isMobile(context);
    showDialog(
      context: context,
      builder: (context) => _OrderDetailsDialog(order: order, isMobile: isMobile),
    );
  }

  Future<void> _updateOrderStatus(order_model.Order order) async {
    final nextStatus = _getNextStatus(order.status);
    if (nextStatus == null) return;

    try {
      await _adminService.updateOrderStatus(order.id, nextStatus);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Pedido actualizado a ${_getStatusLabel(nextStatus)}'),
            backgroundColor: const Color(0xFF4CAF50),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: const Color(0xFFE53935),
          ),
        );
      }
    }
  }

  Future<void> _cancelOrder(order_model.Order order) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF252836),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Cancelar Pedido',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
          ),
        ),
        content: const Text(
          'Estas seguro de que deseas cancelar este pedido?',
          style: TextStyle(
            color: Colors.white70,
            fontFamily: 'Poppins',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'No',
              style: TextStyle(
                color: Colors.white70,
                fontFamily: 'Poppins',
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Si, Cancelar',
              style: TextStyle(
                color: Color(0xFFE53935),
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _adminService.cancelOrder(order.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pedido cancelado'),
              backgroundColor: Color(0xFFE53935),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: const Color(0xFFE53935),
            ),
          );
        }
      }
    }
  }

  // Helper methods
  bool _canUpdateStatus(String status) {
    return status != 'delivered' && status != 'cancelled';
  }

  String? _getNextStatus(String status) {
    switch (status) {
      case 'pending':
        return 'confirmed';
      case 'confirmed':
        return 'preparing';
      case 'preparing':
        return 'ready';
      case 'ready':
        return 'delivered';
      default:
        return null;
    }
  }

  String _getNextStatusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Confirmar';
      case 'confirmed':
        return 'Preparar';
      case 'preparing':
        return 'Listo';
      case 'ready':
        return 'Entregar';
      default:
        return '';
    }
  }

  IconData _getNextStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.check_circle_outline;
      case 'confirmed':
        return Icons.restaurant_rounded;
      case 'preparing':
        return Icons.done_all_rounded;
      case 'ready':
        return Icons.local_shipping_rounded;
      default:
        return Icons.check;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return const Color(0xFFFF9800);
      case 'confirmed':
        return const Color(0xFF2196F3);
      case 'preparing':
        return const Color(0xFFE53935);
      case 'ready':
        return const Color(0xFF9C27B0);
      case 'delivered':
        return const Color(0xFF4CAF50);
      case 'cancelled':
        return const Color(0xFF757575);
      default:
        return const Color(0xFF9E9E9E);
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Pendiente';
      case 'confirmed':
        return 'Confirmado';
      case 'preparing':
        return 'Preparando';
      case 'ready':
        return 'Listo';
      case 'delivered':
        return 'Entregado';
      case 'cancelled':
        return 'Cancelado';
      default:
        return status;
    }
  }

  IconData _getOrderTypeIcon(String orderType) {
    switch (orderType) {
      case 'delivery':
        return Icons.delivery_dining;
      case 'pickup':
        return Icons.shopping_bag_outlined;
      case 'mesa':
        return Icons.table_restaurant;
      default:
        return Icons.receipt_long;
    }
  }

  Color _getOrderTypeColor(String orderType) {
    switch (orderType) {
      case 'delivery':
        return const Color(0xFF2196F3);
      case 'pickup':
        return const Color(0xFF4CAF50);
      case 'mesa':
        return const Color(0xFFFF9800);
      default:
        return const Color(0xFF9E9E9E);
    }
  }

  String _getOrderTypeLabel(String orderType) {
    switch (orderType) {
      case 'delivery':
        return 'Delivery';
      case 'pickup':
        return 'Pickup';
      case 'mesa':
        return 'Mesa';
      default:
        return orderType;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inMinutes < 1) {
      return 'Ahora mismo';
    } else if (diff.inMinutes < 60) {
      return 'Hace ${diff.inMinutes} min';
    } else if (diff.inHours < 24) {
      return 'Hace ${diff.inHours} horas';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    }
  }
}

class _OrderDetailsDialog extends StatelessWidget {
  final order_model.Order order;
  final bool isMobile;

  const _OrderDetailsDialog({required this.order, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final shortId = order.id.length > 8
        ? order.id.substring(order.id.length - 8).toUpperCase()
        : order.id.toUpperCase();

    return Dialog(
      backgroundColor: const Color(0xFF1A1D29),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(isMobile ? 20 : 24)),
      insetPadding: EdgeInsets.all(isMobile ? 16 : 40),
      child: Container(
        width: isMobile ? double.infinity : 500,
        constraints: BoxConstraints(maxHeight: isMobile ? 500 : 600),
        padding: EdgeInsets.all(isMobile ? 16 : 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(isMobile ? 10 : 12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
                    ),
                    borderRadius: BorderRadius.circular(isMobile ? 12 : 14),
                  ),
                  child: Icon(
                    Icons.receipt_long_rounded,
                    color: Colors.white,
                    size: isMobile ? 20 : 24,
                  ),
                ),
                SizedBox(width: isMobile ? 12 : 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pedido #$shortId',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isMobile ? 16 : 20,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        _formatDateTime(order.createdAt),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: isMobile ? 11 : 13,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(
                    Icons.close_rounded,
                    color: Colors.white.withValues(alpha: 0.6),
                    size: isMobile ? 22 : 24,
                  ),
                ),
              ],
            ),
            SizedBox(height: isMobile ? 16 : 24),
            // Items
            Text(
              'Items del Pedido',
              style: TextStyle(
                color: Colors.white,
                fontSize: isMobile ? 14 : 16,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: isMobile ? 10 : 12),
            Flexible(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF252836),
                  borderRadius: BorderRadius.circular(isMobile ? 12 : 14),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.all(isMobile ? 12 : 16),
                  itemCount: order.items.length,
                  separatorBuilder: (_, __) => Divider(
                    color: Colors.white.withValues(alpha: 0.1),
                    height: isMobile ? 20 : 24,
                  ),
                  itemBuilder: (context, index) {
                    final item = order.items[index];
                    return Row(
                      children: [
                        Container(
                          width: isMobile ? 32 : 36,
                          height: isMobile ? 32 : 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFF6C63FF).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              '${item.quantity}x',
                              style: TextStyle(
                                color: const Color(0xFF6C63FF),
                                fontSize: isMobile ? 11 : 13,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: isMobile ? 10 : 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.menuItemName,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isMobile ? 13 : 14,
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (item.selectedModifiers.isNotEmpty)
                                Text(
                                  item.selectedModifiers.map((m) => m.name).join(', '),
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.5),
                                    fontSize: isMobile ? 10 : 12,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          '\$${item.totalPrice.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: const Color(0xFF4ECDC4),
                            fontSize: isMobile ? 13 : 14,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            SizedBox(height: isMobile ? 12 : 16),
            // Total
            Container(
              padding: EdgeInsets.all(isMobile ? 12 : 16),
              decoration: BoxDecoration(
                color: const Color(0xFF252836),
                borderRadius: BorderRadius.circular(isMobile ? 12 : 14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isMobile ? 16 : 18,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '\$${order.totalAmount.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: const Color(0xFF4ECDC4),
                      fontSize: isMobile ? 20 : 24,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
