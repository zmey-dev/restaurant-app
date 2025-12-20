import 'package:flutter/material.dart';

class RevenueChartWidget extends StatelessWidget {
  final List<Map<String, dynamic>> weeklyData;
  final bool isLoading;

  const RevenueChartWidget({
    super.key,
    required this.weeklyData,
    required this.isLoading,
  });

  bool _isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 800;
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
          isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF4CAF50).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.trending_up_rounded,
                            color: Color(0xFF4CAF50),
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ingresos Semanales',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Últimos 7 días',
                                style: TextStyle(
                                  color: Color(0xFF9E9E9E),
                                  fontSize: 11,
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildTotalRevenue(isMobile),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF4CAF50).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.trending_up_rounded,
                            color: Color(0xFF4CAF50),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ingresos Semanales',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Últimos 7 días',
                              style: TextStyle(
                                color: Color(0xFF9E9E9E),
                                fontSize: 12,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    _buildTotalRevenue(isMobile),
                  ],
                ),
          SizedBox(height: isMobile ? 20 : 28),
          if (isLoading)
            Center(
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 30 : 40),
                child: const CircularProgressIndicator(
                  color: Color(0xFF6C63FF),
                ),
              ),
            )
          else
            SizedBox(
              height: isMobile ? 150 : 200,
              child: _buildChart(isMobile),
            ),
        ],
      ),
    );
  }

  Widget _buildTotalRevenue(bool isMobile) {
    double total = 0;
    for (var data in weeklyData) {
      total += (data['revenue'] as num?)?.toDouble() ?? 0;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 16,
        vertical: isMobile ? 8 : 10,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D29),
        borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
      ),
      child: Column(
        crossAxisAlignment: isMobile ? CrossAxisAlignment.start : CrossAxisAlignment.end,
        children: [
          Text(
            'Total Semanal',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: isMobile ? 10 : 11,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '\$${total.toStringAsFixed(2)}',
            style: TextStyle(
              color: const Color(0xFF4CAF50),
              fontSize: isMobile ? 16 : 18,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(bool isMobile) {
    if (weeklyData.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bar_chart_rounded,
              color: Colors.white.withValues(alpha: 0.3),
              size: isMobile ? 40 : 48,
            ),
            SizedBox(height: isMobile ? 8 : 12),
            Text(
              'No hay datos disponibles',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: isMobile ? 12 : 14,
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
      );
    }

    double maxRevenue = 0;
    for (var data in weeklyData) {
      final revenue = (data['revenue'] as num?)?.toDouble() ?? 0;
      if (revenue > maxRevenue) maxRevenue = revenue;
    }
    if (maxRevenue == 0) maxRevenue = 100;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: weeklyData.map((data) {
        final revenue = (data['revenue'] as num?)?.toDouble() ?? 0;
        final percentage = revenue / maxRevenue;
        final dayName = data['dayName'] ?? '';

        return Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 2 : 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Value label
                Text(
                  '\$${revenue.toStringAsFixed(0)}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: isMobile ? 8 : 10,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: isMobile ? 4 : 8),
                // Bar
                Container(
                  height: (isMobile ? 90 : 140) * percentage + 10,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFF6C63FF),
                        const Color(0xFF6C63FF).withValues(alpha: 0.6),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(isMobile ? 4 : 8),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6C63FF).withValues(alpha: 0.3),
                        blurRadius: isMobile ? 4 : 8,
                        offset: Offset(0, isMobile ? 2 : 4),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: isMobile ? 6 : 10),
                // Day label
                Text(
                  isMobile ? dayName.substring(0, dayName.length > 3 ? 3 : dayName.length) : dayName,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: isMobile ? 9 : 12,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
