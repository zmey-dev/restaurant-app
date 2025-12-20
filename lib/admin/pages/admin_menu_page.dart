import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import '../services/admin_service.dart';

class AdminMenuPage extends StatefulWidget {
  const AdminMenuPage({super.key});

  @override
  State<AdminMenuPage> createState() => _AdminMenuPageState();
}

class _AdminMenuPageState extends State<AdminMenuPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AdminService _adminService = AdminService();
  StreamSubscription? _subscription;
  List<Map<String, dynamic>> _menuItems = [];
  List<Map<String, dynamic>> _filteredItems = [];
  String _searchQuery = '';
  String _selectedCategory = '';
  List<String> _categories = [];

  @override
  void initState() {
    super.initState();
    _setupMenuStream();
  }

  void _setupMenuStream() {
    _subscription = _firestore
        .collection('menuItems')
        .orderBy('sortOrder')
        .snapshots()
        .listen((snapshot) {
      if (mounted) {
        final items = snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return data;
        }).toList();

        setState(() {
          _menuItems = items;
          _filteredItems = items;
          _categories = items
              .map((item) => item['categoryId'] as String? ?? '')
              .where((cat) => cat.isNotEmpty)
              .toSet()
              .toList();
        });
        _applyFilters();
      }
    });
  }

  void _applyFilters() {
    setState(() {
      _filteredItems = _menuItems.where((item) {
        final name = item['name'] as String? ?? '';
        final categoryId = item['categoryId'] as String? ?? '';
        final matchesSearch = _searchQuery.isEmpty ||
            name.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesCategory =
            _selectedCategory.isEmpty || categoryId == _selectedCategory;
        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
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
          _buildHeader(isMobile),
          SizedBox(height: isMobile ? 16 : 20),
          _buildStatsRow(isMobile),
          SizedBox(height: isMobile ? 16 : 20),
          _buildFilters(isMobile),
          SizedBox(height: isMobile ? 16 : 20),
          Expanded(child: _buildMenuGrid(isMobile)),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(isMobile ? 10 : 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6C63FF).withValues(alpha: 0.3),
                blurRadius: isMobile ? 8 : 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            Icons.restaurant_menu_rounded,
            color: Colors.white,
            size: isMobile ? 22 : 28,
          ),
        ),
        SizedBox(width: isMobile ? 12 : 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Gestion del Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isMobile ? 18 : 24,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_menuItems.length} productos',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: isMobile ? 12 : 14,
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(bool isMobile) {
    final activeItems =
        _menuItems.where((item) => item['isActive'] != false).length;
    final inactiveItems = _menuItems.length - activeItems;
    final featuredItems =
        _menuItems.where((item) => item['isFeatured'] == true).length;

    final stats = [
      _buildStatCard(
        'Total',
        '${_menuItems.length}',
        Icons.fastfood_rounded,
        const Color(0xFF6C63FF),
        isMobile,
      ),
      _buildStatCard(
        'Activos',
        '$activeItems',
        Icons.check_circle_rounded,
        const Color(0xFF4CAF50),
        isMobile,
      ),
      _buildStatCard(
        'Inactivos',
        '$inactiveItems',
        Icons.pause_circle_rounded,
        const Color(0xFFFF9800),
        isMobile,
      ),
      _buildStatCard(
        'Destacados',
        '$featuredItems',
        Icons.star_rounded,
        const Color(0xFFFFD700),
        isMobile,
      ),
    ];

    if (isMobile) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.6,
        ),
        itemCount: stats.length,
        itemBuilder: (context, index) => stats[index],
      );
    }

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

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 20),
      decoration: BoxDecoration(
        color: const Color(0xFF252836),
        borderRadius: BorderRadius.circular(isMobile ? 12 : 16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isMobile ? 8 : 12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
            ),
            child: Icon(icon, color: color, size: isMobile ? 18 : 24),
          ),
          SizedBox(width: isMobile ? 10 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isMobile ? 16 : 22,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: isMobile ? 10 : 12,
                    fontFamily: 'Poppins',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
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
                _searchQuery = value;
                _applyFilters();
              },
              style: const TextStyle(
                color: Colors.white,
                fontFamily: 'Poppins',
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: 'Buscar productos...',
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
          // Category Filter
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
                value: _selectedCategory,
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
                items: [
                  const DropdownMenuItem(
                    value: '',
                    child: Text('Todas las categorias'),
                  ),
                  ..._categories.map((category) => DropdownMenuItem(
                        value: category,
                        child: Text(_formatCategoryName(category)),
                      )),
                ],
                onChanged: (value) {
                  _selectedCategory = value ?? '';
                  _applyFilters();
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
                _searchQuery = value;
                _applyFilters();
              },
              style: const TextStyle(
                color: Colors.white,
                fontFamily: 'Poppins',
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: 'Buscar productos...',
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
        // Category Filter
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
              value: _selectedCategory,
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
              items: [
                const DropdownMenuItem(
                  value: '',
                  child: Text('Todas las categorias'),
                ),
                ..._categories.map((category) => DropdownMenuItem(
                      value: category,
                      child: Text(_formatCategoryName(category)),
                    )),
              ],
              onChanged: (value) {
                _selectedCategory = value ?? '';
                _applyFilters();
              },
            ),
          ),
        ),
      ],
    );
  }

  String _formatCategoryName(String category) {
    if (category.isEmpty) return category;
    return category
        .split('_')
        .map((word) => word.isNotEmpty
            ? '${word[0].toUpperCase()}${word.substring(1)}'
            : '')
        .join(' ');
  }

  Widget _buildMenuGrid(bool isMobile) {
    if (_filteredItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.restaurant_menu_rounded,
              color: Colors.white.withValues(alpha: 0.3),
              size: isMobile ? 48 : 64,
            ),
            const SizedBox(height: 16),
            Text(
              'No se encontraron productos',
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

    // Calculate responsive columns
    final screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount;
    double childAspectRatio;

    if (screenWidth < 600) {
      crossAxisCount = 2;
      childAspectRatio = 0.75;
    } else if (screenWidth < 900) {
      crossAxisCount = 2;
      childAspectRatio = 0.85;
    } else if (screenWidth < 1200) {
      crossAxisCount = 3;
      childAspectRatio = 0.85;
    } else {
      crossAxisCount = 4;
      childAspectRatio = 0.85;
    }

    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: childAspectRatio,
        crossAxisSpacing: isMobile ? 12 : 16,
        mainAxisSpacing: isMobile ? 12 : 16,
      ),
      itemCount: _filteredItems.length,
      padding: const EdgeInsets.only(bottom: 20),
      itemBuilder: (context, index) {
        return _buildMenuCard(_filteredItems[index], isMobile);
      },
    );
  }

  Widget _buildMenuCard(Map<String, dynamic> item, bool isMobile) {
    final name = item['name'] as String? ?? 'Sin nombre';
    final categoryId = item['categoryId'] as String? ?? '';
    final basePrice = (item['basePrice'] ?? 0).toDouble();
    final imagePath = item['imagePath'] as String? ?? '';
    final isActive = item['isActive'] != false;
    final isFeatured = item['isFeatured'] == true;
    final id = item['id'] as String? ?? '';

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF252836),
        borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
        border: Border.all(
          color: isActive
              ? Colors.white.withValues(alpha: 0.1)
              : const Color(0xFFFF9800).withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          Expanded(
            flex: 3,
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(isMobile ? 16 : 20),
                    ),
                    color: const Color(0xFF1A1D29),
                  ),
                  child: imagePath.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(isMobile ? 16 : 20),
                          ),
                          child: Image.asset(
                            imagePath,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _buildPlaceholder(isMobile),
                          ),
                        )
                      : _buildPlaceholder(isMobile),
                ),
                // Status Badge
                Positioned(
                  top: isMobile ? 8 : 12,
                  right: isMobile ? 8 : 12,
                  child: Row(
                    children: [
                      if (isFeatured)
                        Container(
                          margin: const EdgeInsets.only(right: 4),
                          padding: EdgeInsets.symmetric(
                            horizontal: isMobile ? 6 : 8,
                            vertical: isMobile ? 3 : 4,
                          ),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFFFFD700).withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(
                            Icons.star_rounded,
                            color: Colors.white,
                            size: isMobile ? 12 : 14,
                          ),
                        ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 8 : 10,
                          vertical: isMobile ? 3 : 4,
                        ),
                        decoration: BoxDecoration(
                          color: isActive
                              ? const Color(0xFF4CAF50).withValues(alpha: 0.9)
                              : const Color(0xFFFF9800).withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isActive ? 'Activo' : 'Inactivo',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isMobile ? 9 : 10,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Info
          Expanded(
            flex: 2,
            child: Padding(
              padding: EdgeInsets.all(isMobile ? 10 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isMobile ? 12 : 14,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatCategoryName(categoryId),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: isMobile ? 10 : 12,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${basePrice.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: const Color(0xFF4ECDC4),
                          fontSize: isMobile ? 14 : 18,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Row(
                        children: [
                          _buildActionIcon(
                            isActive
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            isActive
                                ? const Color(0xFFFF9800)
                                : const Color(0xFF4CAF50),
                            () => _toggleItemStatus(id, isActive),
                            isMobile,
                          ),
                          SizedBox(width: isMobile ? 6 : 8),
                          _buildActionIcon(
                            Icons.edit_rounded,
                            const Color(0xFF6C63FF),
                            () => _showEditPriceDialog(item),
                            isMobile,
                          ),
                        ],
                      ),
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

  Widget _buildPlaceholder(bool isMobile) {
    return Center(
      child: Icon(
        Icons.fastfood_rounded,
        color: Colors.white.withValues(alpha: 0.3),
        size: isMobile ? 36 : 48,
      ),
    );
  }

  Widget _buildActionIcon(IconData icon, Color color, VoidCallback onTap, bool isMobile) {
    return Material(
      color: color.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(isMobile ? 6 : 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(isMobile ? 6 : 8),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 6 : 8),
          child: Icon(icon, color: color, size: isMobile ? 16 : 18),
        ),
      ),
    );
  }

  Future<void> _toggleItemStatus(String itemId, bool currentStatus) async {
    try {
      await _adminService.toggleMenuItemAvailability(itemId, !currentStatus);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              currentStatus ? 'Producto desactivado' : 'Producto activado',
            ),
            backgroundColor: currentStatus
                ? const Color(0xFFFF9800)
                : const Color(0xFF4CAF50),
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

  void _showEditPriceDialog(Map<String, dynamic> item) {
    final basePrice = (item['basePrice'] ?? 0).toDouble();
    final priceController =
        TextEditingController(text: basePrice.toStringAsFixed(2));
    final itemId = item['id'] as String? ?? '';
    final itemName = item['name'] as String? ?? '';

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1A1D29),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.edit_rounded,
                color: Color(0xFF6C63FF),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Editar Precio',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              itemName,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontFamily: 'Poppins',
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: priceController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(
                color: Colors.white,
                fontFamily: 'Poppins',
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                prefixText: '\$ ',
                prefixStyle: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontFamily: 'Poppins',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
                filled: true,
                fillColor: const Color(0xFF252836),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancelar',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontFamily: 'Poppins',
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final newPrice = double.tryParse(priceController.text);
              if (newPrice != null && newPrice > 0) {
                try {
                  await _adminService.updateMenuItemPrice(itemId, newPrice);
                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                  }
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Precio de $itemName actualizado'),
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
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Guardar',
              style: TextStyle(
                color: Colors.white,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
