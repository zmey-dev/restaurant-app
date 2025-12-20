import 'package:flutter/material.dart';
import 'dart:async';
import '../services/admin_service.dart';

class AdminBranchesPage extends StatefulWidget {
  const AdminBranchesPage({super.key});

  @override
  State<AdminBranchesPage> createState() => _AdminBranchesPageState();
}

class _AdminBranchesPageState extends State<AdminBranchesPage> {
  final AdminService _adminService = AdminService();
  StreamSubscription? _subscription;
  List<Map<String, dynamic>> _branches = [];

  bool _isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 800;
  }

  @override
  void initState() {
    super.initState();
    _setupBranchesStream();
  }

  void _setupBranchesStream() {
    _subscription = _adminService.getAllBranchesStream().listen((branches) {
      if (mounted) {
        setState(() {
          _branches = branches;
        });
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = _isMobile(context);

    return Column(
      children: [
        _buildHeader(isMobile),
        SizedBox(height: isMobile ? 16 : 24),
        Expanded(child: _buildBranchesList(isMobile)),
      ],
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
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6C63FF).withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.store_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sucursales',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${_branches.length} registradas',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 13,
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
            Icons.store_rounded,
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
                'Gestión de Sucursales',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_branches.length} sucursales registradas',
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

  Widget _buildBranchesList(bool isMobile) {
    if (_branches.isEmpty) {
      return _buildEmptyState(isMobile);
    }

    return ListView.builder(
      itemCount: _branches.length,
      padding: EdgeInsets.only(bottom: isMobile ? 16 : 20),
      itemBuilder: (context, index) {
        return _buildBranchCard(_branches[index], isMobile);
      },
    );
  }

  Widget _buildEmptyState(bool isMobile) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(isMobile ? 24 : 32),
            margin: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 0),
            decoration: BoxDecoration(
              color: const Color(0xFF252836),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.store_mall_directory_outlined,
                  color: Colors.white.withValues(alpha: 0.3),
                  size: isMobile ? 60 : 80,
                ),
                SizedBox(height: isMobile ? 16 : 24),
                Text(
                  'No hay sucursales registradas',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: isMobile ? 16 : 18,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Las sucursales aparecerán aquí cuando se agreguen',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: isMobile ? 12 : 14,
                    fontFamily: 'Poppins',
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBranchCard(Map<String, dynamic> branch, bool isMobile) {
    final name = branch['name'] ?? 'Sin nombre';
    final address = branch['address'] ?? 'Sin dirección';
    final phone = branch['phone'] ?? '';
    final isOpen = branch['isOpen'] ?? true;
    final openTime = branch['openTime'] ?? '08:00';
    final closeTime = branch['closeTime'] ?? '22:00';

    return Container(
      margin: EdgeInsets.only(bottom: isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: const Color(0xFF252836),
        borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
        border: Border.all(
          color: isOpen
              ? const Color(0xFF4CAF50).withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(isMobile ? 16 : 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF6C63FF).withValues(alpha: 0.1),
                  const Color(0xFF4ECDC4).withValues(alpha: 0.1),
                ],
              ),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(isMobile ? 16 : 20),
              ),
            ),
            child: isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF6C63FF).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.storefront_rounded,
                              color: Color(0xFF6C63FF),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          _buildStatusBadge(isOpen, isMobile),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_rounded,
                            color: Colors.white.withValues(alpha: 0.5),
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              address,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 12,
                                fontFamily: 'Poppins',
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6C63FF).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.storefront_rounded,
                          color: Color(0xFF6C63FF),
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_rounded,
                                  color: Colors.white.withValues(alpha: 0.5),
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    address,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.6),
                                      fontSize: 13,
                                      fontFamily: 'Poppins',
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      _buildStatusBadge(isOpen, isMobile),
                    ],
                  ),
          ),
          // Details
          Padding(
            padding: EdgeInsets.all(isMobile ? 16 : 20),
            child: Column(
              children: [
                isMobile
                    ? Column(
                        children: [
                          _buildInfoTile(
                            Icons.schedule_rounded,
                            'Horario',
                            '$openTime - $closeTime',
                            const Color(0xFF2196F3),
                            isMobile,
                          ),
                          const SizedBox(height: 12),
                          _buildInfoTile(
                            Icons.phone_rounded,
                            'Teléfono',
                            phone.isNotEmpty ? phone : 'N/A',
                            const Color(0xFF4CAF50),
                            isMobile,
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: _buildInfoTile(
                              Icons.schedule_rounded,
                              'Horario',
                              '$openTime - $closeTime',
                              const Color(0xFF2196F3),
                              isMobile,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildInfoTile(
                              Icons.phone_rounded,
                              'Teléfono',
                              phone.isNotEmpty ? phone : 'N/A',
                              const Color(0xFF4CAF50),
                              isMobile,
                            ),
                          ),
                        ],
                      ),
                SizedBox(height: isMobile ? 12 : 16),
                // Actions
                isMobile
                    ? Column(
                        children: [
                          _buildActionButton(
                            isOpen ? 'Cerrar Sucursal' : 'Abrir Sucursal',
                            isOpen ? Icons.lock_rounded : Icons.lock_open_rounded,
                            isOpen ? const Color(0xFFFF9800) : const Color(0xFF4CAF50),
                            () => _toggleBranchStatus(branch, !isOpen),
                            isMobile,
                          ),
                          const SizedBox(height: 10),
                          _buildActionButton(
                            'Editar Horario',
                            Icons.edit_calendar_rounded,
                            const Color(0xFF6C63FF),
                            () => _showEditScheduleDialog(branch),
                            isMobile,
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: _buildActionButton(
                              isOpen ? 'Cerrar Sucursal' : 'Abrir Sucursal',
                              isOpen ? Icons.lock_rounded : Icons.lock_open_rounded,
                              isOpen ? const Color(0xFFFF9800) : const Color(0xFF4CAF50),
                              () => _toggleBranchStatus(branch, !isOpen),
                              isMobile,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildActionButton(
                              'Editar Horario',
                              Icons.edit_calendar_rounded,
                              const Color(0xFF6C63FF),
                              () => _showEditScheduleDialog(branch),
                              isMobile,
                            ),
                          ),
                        ],
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(bool isOpen, bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 16,
        vertical: isMobile ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: isOpen
            ? const Color(0xFF4CAF50).withValues(alpha: 0.15)
            : const Color(0xFFE53935).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: isMobile ? 6 : 8,
            height: isMobile ? 6 : 8,
            decoration: BoxDecoration(
              color: isOpen ? const Color(0xFF4CAF50) : const Color(0xFFE53935),
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: isMobile ? 6 : 8),
          Text(
            isOpen ? 'Abierto' : 'Cerrado',
            style: TextStyle(
              color: isOpen ? const Color(0xFF4CAF50) : const Color(0xFFE53935),
              fontSize: isMobile ? 11 : 13,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value, Color color, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D29),
        borderRadius: BorderRadius.circular(isMobile ? 12 : 14),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isMobile ? 8 : 10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(isMobile ? 8 : 10),
            ),
            child: Icon(icon, color: color, size: isMobile ? 18 : 20),
          ),
          SizedBox(width: isMobile ? 10 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: isMobile ? 10 : 11,
                    fontFamily: 'Poppins',
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isMobile ? 13 : 14,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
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

  Widget _buildActionButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
    bool isMobile,
  ) {
    return Material(
      color: color.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: isMobile ? 12 : 14,
            horizontal: isMobile ? 12 : 16,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: isMobile ? 18 : 20),
              SizedBox(width: isMobile ? 8 : 10),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: isMobile ? 12 : 13,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _toggleBranchStatus(
    Map<String, dynamic> branch,
    bool isOpen,
  ) async {
    try {
      await _adminService.updateBranch(branch['id'], {'isOpen': isOpen});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isOpen
                  ? '${branch['name']} está ahora abierto'
                  : '${branch['name']} está ahora cerrado',
            ),
            backgroundColor:
                isOpen ? const Color(0xFF4CAF50) : const Color(0xFFFF9800),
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

  void _showEditScheduleDialog(Map<String, dynamic> branch) {
    final openTimeController =
        TextEditingController(text: branch['openTime'] ?? '08:00');
    final closeTimeController =
        TextEditingController(text: branch['closeTime'] ?? '22:00');
    final isMobile = _isMobile(context);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1A1D29),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(isMobile ? 20 : 24),
        ),
        contentPadding: EdgeInsets.all(isMobile ? 16 : 24),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(isMobile ? 8 : 10),
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
              ),
              child: Icon(
                Icons.schedule_rounded,
                color: const Color(0xFF6C63FF),
                size: isMobile ? 20 : 24,
              ),
            ),
            SizedBox(width: isMobile ? 10 : 12),
            Expanded(
              child: Text(
                'Editar Horario',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: isMobile ? 16 : 18,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              branch['name'] ?? '',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontFamily: 'Poppins',
                fontSize: isMobile ? 13 : 14,
              ),
            ),
            SizedBox(height: isMobile ? 16 : 24),
            isMobile
                ? Column(
                    children: [
                      _buildTimeField(
                        'Apertura',
                        openTimeController,
                        const Color(0xFF4CAF50),
                        isMobile,
                      ),
                      const SizedBox(height: 12),
                      _buildTimeField(
                        'Cierre',
                        closeTimeController,
                        const Color(0xFFE53935),
                        isMobile,
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        child: _buildTimeField(
                          'Apertura',
                          openTimeController,
                          const Color(0xFF4CAF50),
                          isMobile,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildTimeField(
                          'Cierre',
                          closeTimeController,
                          const Color(0xFFE53935),
                          isMobile,
                        ),
                      ),
                    ],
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
                fontSize: isMobile ? 13 : 14,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _adminService.updateBranch(branch['id'], {
                  'openTime': openTimeController.text,
                  'closeTime': closeTimeController.text,
                });
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Horario actualizado'),
                      backgroundColor: Color(0xFF4CAF50),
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
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 16 : 20,
                vertical: isMobile ? 10 : 12,
              ),
            ),
            child: Text(
              'Guardar',
              style: TextStyle(
                color: Colors.white,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: isMobile ? 13 : 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeField(
    String label,
    TextEditingController controller,
    Color color,
    bool isMobile,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: isMobile ? 11 : 12,
            fontFamily: 'Poppins',
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Poppins',
            fontSize: isMobile ? 14 : 16,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            prefixIcon: Icon(
              label == 'Apertura'
                  ? Icons.wb_sunny_rounded
                  : Icons.nights_stay_rounded,
              color: color,
              size: isMobile ? 18 : 20,
            ),
            filled: true,
            fillColor: const Color(0xFF252836),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
              borderSide: BorderSide.none,
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: isMobile ? 12 : 16,
              vertical: isMobile ? 12 : 14,
            ),
          ),
        ),
      ],
    );
  }
}
