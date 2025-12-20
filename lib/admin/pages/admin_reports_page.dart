import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/admin_service.dart';
import '../services/export_service.dart';

class AdminReportsPage extends StatefulWidget {
  const AdminReportsPage({super.key});

  @override
  State<AdminReportsPage> createState() => _AdminReportsPageState();
}

class _AdminReportsPageState extends State<AdminReportsPage> {
  final AdminService _adminService = AdminService();
  final ExportService _exportService = ExportService();
  Map<String, dynamic> _monthlyReport = {};
  bool _isExporting = false;
  List<Map<String, dynamic>> _weeklyData = [];
  Map<String, int> _orderTypeDistribution = {};
  List<Map<String, dynamic>> _topItems = [];
  bool _isLoading = true;
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  bool _isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 800;
  }

  bool _isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= 800 && width < 1200;
  }

  @override
  void initState() {
    super.initState();
    _loadReportData();
  }

  Future<void> _loadReportData() async {
    setState(() => _isLoading = true);

    try {
      final results = await Future.wait([
        _adminService.getMonthlyReport(_selectedYear, _selectedMonth),
        _adminService.getWeeklyRevenueData(),
        _adminService.getOrderTypeDistribution(),
        _adminService.getTopSellingItems(limit: 5),
      ]);

      if (mounted) {
        setState(() {
          _monthlyReport = results[0] as Map<String, dynamic>;
          _weeklyData = results[1] as List<Map<String, dynamic>>;
          _orderTypeDistribution = results[2] as Map<String, int>;
          _topItems = results[3] as List<Map<String, dynamic>>;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error cargando reportes: $e'),
            backgroundColor: const Color(0xFFE53935),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = _isMobile(context);
    final isTablet = _isTablet(context);

    return _isLoading
        ? const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF6C63FF),
            ),
          )
        : SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(isMobile),
                SizedBox(height: isMobile ? 16 : 24),
                _buildMonthSelector(isMobile),
                SizedBox(height: isMobile ? 16 : 24),
                _buildSummaryCards(isMobile),
                SizedBox(height: isMobile ? 16 : 24),
                (isMobile || isTablet)
                    ? Column(
                        children: [
                          _buildWeeklyChart(isMobile),
                          SizedBox(height: isMobile ? 16 : 20),
                          _buildOrderTypeChart(isMobile),
                          SizedBox(height: isMobile ? 16 : 20),
                          _buildTopItemsCard(isMobile),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 2,
                            child: _buildWeeklyChart(isMobile),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              children: [
                                _buildOrderTypeChart(isMobile),
                                const SizedBox(height: 20),
                                _buildTopItemsCard(isMobile),
                              ],
                            ),
                          ),
                        ],
                      ),
                const SizedBox(height: 20),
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
                  Icons.analytics_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Reportes',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Estadísticas del negocio',
                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildExportButton(isMobile)),
              const SizedBox(width: 12),
              Expanded(child: _buildRefreshButton(isMobile)),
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
            Icons.analytics_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),
        const SizedBox(width: 16),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reportes y Análisis',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Estadísticas detalladas del negocio',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 14,
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _buildExportButton(isMobile),
        const SizedBox(width: 12),
        _buildRefreshButton(isMobile),
      ],
    );
  }

  Widget _buildExportButton(bool isMobile) {
    return Material(
      color: const Color(0xFF4CAF50).withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(isMobile ? 12 : 14),
      child: InkWell(
        borderRadius: BorderRadius.circular(isMobile ? 12 : 14),
        onTap: _isExporting ? null : _showExportDialog,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 16 : 20,
            vertical: isMobile ? 10 : 12,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_isExporting)
                SizedBox(
                  width: isMobile ? 16 : 18,
                  height: isMobile ? 16 : 18,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFF4CAF50),
                  ),
                )
              else
                Icon(
                  Icons.download_rounded,
                  color: const Color(0xFF4CAF50),
                  size: isMobile ? 20 : 22,
                ),
              SizedBox(width: isMobile ? 8 : 10),
              Text(
                'Exportar',
                style: TextStyle(
                  color: const Color(0xFF4CAF50),
                  fontSize: isMobile ? 13 : 14,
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

  void _showExportDialog() {
    final isMobile = _isMobile(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF252836),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.download_rounded,
                color: Color(0xFF4CAF50),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Exportar Datos',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildExportOption(
              'Pedidos',
              'Exportar historial de pedidos',
              Icons.receipt_long_rounded,
              const Color(0xFF2196F3),
              () => _exportData('orders'),
            ),
            const SizedBox(height: 12),
            _buildExportOption(
              'Usuarios',
              'Exportar lista de usuarios',
              Icons.people_rounded,
              const Color(0xFF9C27B0),
              () => _exportData('users'),
            ),
            const SizedBox(height: 12),
            _buildExportOption(
              'Menú',
              'Exportar items del menú',
              Icons.restaurant_menu_rounded,
              const Color(0xFFFF9800),
              () => _exportData('menu'),
            ),
            const SizedBox(height: 12),
            _buildExportOption(
              'Promociones',
              'Exportar promociones activas',
              Icons.local_offer_rounded,
              const Color(0xFF4ECDC4),
              () => _exportData('promotions'),
            ),
            const SizedBox(height: 12),
            _buildExportOption(
              'Reporte Completo',
              'Exportar todos los datos (JSON)',
              Icons.folder_zip_rounded,
              const Color(0xFF6C63FF),
              () => _exportData('full'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cerrar',
              style: TextStyle(
                color: Colors.white70,
                fontFamily: 'Poppins',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExportOption(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Material(
      color: const Color(0xFF1A1D29),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 11,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white.withValues(alpha: 0.3),
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _exportData(String type) async {
    Navigator.pop(context); // Close dialog

    setState(() => _isExporting = true);

    try {
      String csvData = '';
      String fileName = '';

      switch (type) {
        case 'orders':
          csvData = await _exportService.exportOrdersToCSV();
          fileName = 'pedidos_${DateTime.now().millisecondsSinceEpoch}.csv';
          break;
        case 'users':
          csvData = await _exportService.exportUsersToCSV();
          fileName = 'usuarios_${DateTime.now().millisecondsSinceEpoch}.csv';
          break;
        case 'menu':
          csvData = await _exportService.exportMenuToCSV();
          fileName = 'menu_${DateTime.now().millisecondsSinceEpoch}.csv';
          break;
        case 'promotions':
          csvData = await _exportService.exportPromotionsToCSV();
          fileName = 'promociones_${DateTime.now().millisecondsSinceEpoch}.csv';
          break;
        case 'full':
          final fullData = await _exportService.getFullExportData();
          csvData = _exportService.getFullExportAsJson(fullData);
          fileName = 'reporte_completo_${DateTime.now().millisecondsSinceEpoch}.json';
          break;
      }

      if (csvData.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No hay datos para exportar'),
              backgroundColor: Color(0xFFFF9800),
            ),
          );
        }
        return;
      }

      // Show success with data preview
      if (mounted) {
        _showExportSuccessDialog(csvData, fileName, type == 'full');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al exportar: $e'),
            backgroundColor: const Color(0xFFE53935),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  void _showExportSuccessDialog(String data, String fileName, bool isJson) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF252836),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF4CAF50),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Exportación Lista',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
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
              'Archivo: $fileName',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 12,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 12),
            Container(
              height: 200,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1D29),
                borderRadius: BorderRadius.circular(10),
              ),
              child: SingleChildScrollView(
                child: SelectableText(
                  data.length > 2000 ? '${data.substring(0, 2000)}...' : data,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 10,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Copia el contenido o usa el botón para copiar al portapapeles.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 11,
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cerrar',
              style: TextStyle(
                color: Colors.white70,
                fontFamily: 'Poppins',
              ),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              // Copy to clipboard
              _copyToClipboard(data);
              Navigator.pop(context);
            },
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: const Text(
              'Copiar',
              style: TextStyle(fontFamily: 'Poppins'),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Datos copiados al portapapeles'),
        backgroundColor: Color(0xFF4CAF50),
      ),
    );
  }

  Widget _buildRefreshButton(bool isMobile) {
    return Material(
      color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(isMobile ? 12 : 14),
      child: InkWell(
        borderRadius: BorderRadius.circular(isMobile ? 12 : 14),
        onTap: _loadReportData,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 16 : 20,
            vertical: isMobile ? 10 : 12,
          ),
          child: Row(
            mainAxisSize: isMobile ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.refresh_rounded,
                color: const Color(0xFF6C63FF),
                size: isMobile ? 20 : 22,
              ),
              SizedBox(width: isMobile ? 8 : 10),
              Text(
                'Actualizar',
                style: TextStyle(
                  color: const Color(0xFF6C63FF),
                  fontSize: isMobile ? 13 : 14,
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

  Widget _buildMonthSelector(bool isMobile) {
    final months = [
      'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
      'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
    ];

    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: const Color(0xFF252836),
        borderRadius: BorderRadius.circular(isMobile ? 14 : 16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_month_rounded,
                      color: Color(0xFF6C63FF),
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Período:',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A1D29),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: _selectedMonth,
                            isExpanded: true,
                            dropdownColor: const Color(0xFF252836),
                            style: const TextStyle(
                              color: Colors.white,
                              fontFamily: 'Poppins',
                              fontSize: 13,
                            ),
                            items: List.generate(12, (index) {
                              return DropdownMenuItem(
                                value: index + 1,
                                child: Text(months[index]),
                              );
                            }),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _selectedMonth = value);
                                _loadReportData();
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1D29),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: _selectedYear,
                          dropdownColor: const Color(0xFF252836),
                          style: const TextStyle(
                            color: Colors.white,
                            fontFamily: 'Poppins',
                            fontSize: 13,
                          ),
                          items: List.generate(5, (index) {
                            final year = DateTime.now().year - index;
                            return DropdownMenuItem(
                              value: year,
                              child: Text('$year'),
                            );
                          }),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _selectedYear = value);
                              _loadReportData();
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            )
          : Row(
              children: [
                const Icon(
                  Icons.calendar_month_rounded,
                  color: Color(0xFF6C63FF),
                  size: 24,
                ),
                const SizedBox(width: 16),
                const Text(
                  'Período:',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1D29),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: _selectedMonth,
                      dropdownColor: const Color(0xFF252836),
                      style: const TextStyle(
                        color: Colors.white,
                        fontFamily: 'Poppins',
                        fontSize: 14,
                      ),
                      items: List.generate(12, (index) {
                        return DropdownMenuItem(
                          value: index + 1,
                          child: Text(months[index]),
                        );
                      }),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedMonth = value);
                          _loadReportData();
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1D29),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: _selectedYear,
                      dropdownColor: const Color(0xFF252836),
                      style: const TextStyle(
                        color: Colors.white,
                        fontFamily: 'Poppins',
                        fontSize: 14,
                      ),
                      items: List.generate(5, (index) {
                        final year = DateTime.now().year - index;
                        return DropdownMenuItem(
                          value: year,
                          child: Text('$year'),
                        );
                      }),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedYear = value);
                          _loadReportData();
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSummaryCards(bool isMobile) {
    final revenue = (_monthlyReport['totalRevenue'] ?? 0).toDouble();
    final orders = _monthlyReport['totalOrders'] ?? 0;
    final completed = _monthlyReport['completedOrders'] ?? 0;
    final cancelled = _monthlyReport['cancelledOrders'] ?? 0;
    final avgOrder = (_monthlyReport['averageOrderValue'] ?? 0).toDouble();

    final cards = [
      _buildSummaryCard(
        'Ingresos',
        '\$${revenue.toStringAsFixed(2)}',
        Icons.attach_money_rounded,
        const Color(0xFF4CAF50),
        isMobile,
      ),
      _buildSummaryCard(
        'Pedidos',
        '$orders',
        Icons.receipt_long_rounded,
        const Color(0xFF2196F3),
        isMobile,
      ),
      _buildSummaryCard(
        'Completados',
        '$completed',
        Icons.check_circle_rounded,
        const Color(0xFF4ECDC4),
        isMobile,
      ),
      _buildSummaryCard(
        'Cancelados',
        '$cancelled',
        Icons.cancel_rounded,
        const Color(0xFFE53935),
        isMobile,
      ),
      _buildSummaryCard(
        'Promedio',
        '\$${avgOrder.toStringAsFixed(2)}',
        Icons.trending_up_rounded,
        const Color(0xFFFF9800),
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
          childAspectRatio: 1.4,
        ),
        itemCount: cards.length,
        itemBuilder: (context, index) => cards[index],
      );
    }

    return Row(
      children: cards.map((card) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: cards.indexOf(card) < cards.length - 1 ? 16 : 0,
            ),
            child: card,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSummaryCard(
      String label, String value, IconData icon, Color color, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 14 : 20),
      decoration: BoxDecoration(
        color: const Color(0xFF252836),
        borderRadius: BorderRadius.circular(isMobile ? 14 : 16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(isMobile ? 8 : 10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(isMobile ? 8 : 10),
                ),
                child: Icon(icon, color: color, size: isMobile ? 18 : 22),
              ),
              const Spacer(),
            ],
          ),
          SizedBox(height: isMobile ? 10 : 16),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: isMobile ? 18 : 24,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: isMobile ? 11 : 12,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: const Color(0xFF252836),
        borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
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
                  Icons.bar_chart_rounded,
                  color: const Color(0xFF6C63FF),
                  size: isMobile ? 18 : 22,
                ),
              ),
              SizedBox(width: isMobile ? 10 : 12),
              Expanded(
                child: Text(
                  isMobile ? 'Ingresos Semanal' : 'Ingresos de la Semana',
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
          SizedBox(
            height: isMobile ? 160 : 200,
            child: _weeklyData.isEmpty
                ? Center(
                    child: Text(
                      'Sin datos para mostrar',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontFamily: 'Poppins',
                        fontSize: isMobile ? 12 : 14,
                      ),
                    ),
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: _weeklyData.map((data) {
                      final revenue = (data['revenue'] ?? 0).toDouble();
                      final maxRevenue = _weeklyData.fold<double>(
                        0,
                        (max, d) {
                          final r = (d['revenue'] ?? 0).toDouble();
                          return r > max ? r : max;
                        },
                      );
                      final heightPercent =
                          maxRevenue > 0 ? revenue / maxRevenue : 0.0;

                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: isMobile ? 2 : 4,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                '\$${revenue.toInt()}',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.7),
                                  fontSize: isMobile ? 8 : 10,
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: isMobile ? 4 : 8),
                              Container(
                                height: (isMobile ? 100.0 : 140.0) * heightPercent,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      const Color(0xFF6C63FF),
                                      const Color(0xFF4ECDC4)
                                          .withValues(alpha: 0.8),
                                    ],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    isMobile ? 6 : 8,
                                  ),
                                ),
                              ),
                              SizedBox(height: isMobile ? 4 : 8),
                              Text(
                                data['dayName'] ?? '',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.5),
                                  fontSize: isMobile ? 9 : 11,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderTypeChart(bool isMobile) {
    final total = _orderTypeDistribution.values.fold<int>(0, (a, b) => a + b);

    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: const Color(0xFF252836),
        borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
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
                  color: const Color(0xFF4ECDC4).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
                ),
                child: Icon(
                  Icons.pie_chart_rounded,
                  color: const Color(0xFF4ECDC4),
                  size: isMobile ? 18 : 22,
                ),
              ),
              SizedBox(width: isMobile ? 10 : 12),
              Text(
                'Tipos de Pedido',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isMobile ? 14 : 16,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: isMobile ? 16 : 20),
          _buildOrderTypeRow('Pickup', _orderTypeDistribution['pickup'] ?? 0,
              total, const Color(0xFF4CAF50), isMobile),
          SizedBox(height: isMobile ? 10 : 12),
          _buildOrderTypeRow('Delivery', _orderTypeDistribution['delivery'] ?? 0,
              total, const Color(0xFF2196F3), isMobile),
          SizedBox(height: isMobile ? 10 : 12),
          _buildOrderTypeRow('Mesa', _orderTypeDistribution['mesa'] ?? 0, total,
              const Color(0xFFFF9800), isMobile),
        ],
      ),
    );
  }

  Widget _buildOrderTypeRow(String label, int count, int total, Color color, bool isMobile) {
    final percent = total > 0 ? (count / total * 100) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: isMobile ? 10 : 12,
                  height: isMobile ? 10 : 12,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                SizedBox(width: isMobile ? 6 : 8),
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: isMobile ? 12 : 13,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
            Text(
              '$count (${percent.toStringAsFixed(1)}%)',
              style: TextStyle(
                color: Colors.white,
                fontSize: isMobile ? 12 : 13,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        SizedBox(height: isMobile ? 4 : 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: percent / 100,
            backgroundColor: Colors.white.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: isMobile ? 5 : 6,
          ),
        ),
      ],
    );
  }

  Widget _buildTopItemsCard(bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: const Color(0xFF252836),
        borderRadius: BorderRadius.circular(isMobile ? 16 : 20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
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
              Text(
                'Más Vendidos',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isMobile ? 14 : 16,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: isMobile ? 12 : 16),
          if (_topItems.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 16 : 20),
                child: Text(
                  'Sin datos',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontFamily: 'Poppins',
                    fontSize: isMobile ? 12 : 14,
                  ),
                ),
              ),
            )
          else
            ..._topItems.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return _buildTopItemRow(index + 1, item, isMobile);
            }),
        ],
      ),
    );
  }

  Widget _buildTopItemRow(int rank, Map<String, dynamic> item, bool isMobile) {
    final name = item['name'] ?? 'Unknown';
    final count = item['count'] ?? 0;

    return Padding(
      padding: EdgeInsets.only(bottom: isMobile ? 10 : 12),
      child: Row(
        children: [
          Container(
            width: isMobile ? 24 : 28,
            height: isMobile ? 24 : 28,
            decoration: BoxDecoration(
              color: _getRankColor(rank).withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(isMobile ? 5 : 6),
            ),
            child: Center(
              child: Text(
                '#$rank',
                style: TextStyle(
                  color: _getRankColor(rank),
                  fontSize: isMobile ? 10 : 11,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          SizedBox(width: isMobile ? 10 : 12),
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                color: Colors.white,
                fontSize: isMobile ? 12 : 13,
                fontFamily: 'Poppins',
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '$count',
            style: TextStyle(
              color: const Color(0xFF6C63FF),
              fontSize: isMobile ? 12 : 13,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Color _getRankColor(int rank) {
    switch (rank) {
      case 1:
        return const Color(0xFFFFD700);
      case 2:
        return const Color(0xFFC0C0C0);
      case 3:
        return const Color(0xFFCD7F32);
      default:
        return const Color(0xFF6C63FF);
    }
  }
}
