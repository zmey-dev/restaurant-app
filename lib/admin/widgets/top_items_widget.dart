import 'package:flutter/material.dart';
import '../services/admin_service.dart';

class TopItemsWidget extends StatefulWidget {
  const TopItemsWidget({super.key});

  @override
  State<TopItemsWidget> createState() => _TopItemsWidgetState();
}

class _TopItemsWidgetState extends State<TopItemsWidget> {
  final AdminService _adminService = AdminService();
  List<Map<String, dynamic>> _topItems = [];
  bool _isLoading = true;

  bool _isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 800;
  }

  @override
  void initState() {
    super.initState();
    _loadTopItems();
  }

  Future<void> _loadTopItems() async {
    final items = await _adminService.getTopSellingItems(limit: 5);
    if (mounted) {
      setState(() {
        _topItems = items;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = _isMobile(context);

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
                  color: const Color(0xFFFF9800).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
                ),
                child: Icon(
                  Icons.local_fire_department_rounded,
                  color: const Color(0xFFFF9800),
                  size: isMobile ? 18 : 22,
                ),
              ),
              SizedBox(width: isMobile ? 10 : 12),
              Expanded(
                child: Text(
                  isMobile ? 'Más Vendidos' : 'Productos Más Vendidos',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isMobile ? 14 : 16,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: isMobile ? 16 : 20),
          if (_isLoading)
            Center(
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 24 : 40),
                child: const CircularProgressIndicator(
                  color: Color(0xFF6C63FF),
                  strokeWidth: 2,
                ),
              ),
            )
          else if (_topItems.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 24 : 40),
                child: Column(
                  children: [
                    Icon(
                      Icons.trending_up_outlined,
                      color: Colors.white.withValues(alpha: 0.3),
                      size: isMobile ? 36 : 48,
                    ),
                    SizedBox(height: isMobile ? 8 : 12),
                    Text(
                      'Sin datos de ventas',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: isMobile ? 12 : 14,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Column(
              children: _topItems.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                return _buildTopItem(index + 1, item, isMobile);
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildTopItem(int rank, Map<String, dynamic> item, bool isMobile) {
    final name = item['name'] ?? 'Unknown';
    final count = item['count'] ?? 0;

    return Container(
      margin: EdgeInsets.only(bottom: isMobile ? 8 : 12),
      padding: EdgeInsets.all(isMobile ? 10 : 14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D29),
        borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Rank badge
          Container(
            width: isMobile ? 26 : 32,
            height: isMobile ? 26 : 32,
            decoration: BoxDecoration(
              color: _getRankColor(rank).withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(isMobile ? 6 : 8),
            ),
            child: Center(
              child: Text(
                '#$rank',
                style: TextStyle(
                  color: _getRankColor(rank),
                  fontSize: isMobile ? 10 : 12,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          SizedBox(width: isMobile ? 10 : 14),
          // Item name
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                color: Colors.white,
                fontSize: isMobile ? 12 : 14,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Count badge
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 8 : 12,
              vertical: isMobile ? 4 : 6,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.shopping_cart_outlined,
                  color: const Color(0xFF6C63FF),
                  size: isMobile ? 12 : 14,
                ),
                SizedBox(width: isMobile ? 4 : 6),
                Text(
                  '$count',
                  style: TextStyle(
                    color: const Color(0xFF6C63FF),
                    fontSize: isMobile ? 11 : 13,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getRankColor(int rank) {
    switch (rank) {
      case 1:
        return const Color(0xFFFFD700); // Gold
      case 2:
        return const Color(0xFFC0C0C0); // Silver
      case 3:
        return const Color(0xFFCD7F32); // Bronze
      default:
        return const Color(0xFF6C63FF);
    }
  }
}
