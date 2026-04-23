import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:smart_wardrobe_app/providers/wardrobe_provider.dart';
import 'package:smart_wardrobe_app/theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _statsData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final provider = Provider.of<WardrobeProvider>(context, listen: false);
    final data = await provider.fetchStats();
    if (mounted) {
      setState(() {
        _statsData = data;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _statsData == null
                ? const Center(child: Text('Failed to load stats'))
                : RefreshIndicator(
                    onRefresh: _loadStats,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeader(),
                          const SizedBox(height: 32),
                          _buildTotalItemsCard(),
                          const SizedBox(height: 32),
                          const Text('Category Distribution', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 16),
                          _buildCategoryChart(),
                          const SizedBox(height: 32),
                          const Text('Season Distribution', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 16),
                          _buildSeasonChart(),
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Profile',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.text),
            ),
            Text(
              'Wardrobe Insights',
              style: TextStyle(fontSize: 16, color: AppTheme.secondaryText),
            ),
          ],
        ),
        const CircleAvatar(
          radius: 24,
          backgroundColor: AppTheme.primary,
          child: Icon(LucideIcons.user, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildTotalItemsCard() {
    final total = _statsData!['total'] ?? 0;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Total Items',
                style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Text(
                total.toString(),
                style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(LucideIcons.shirt, color: Colors.white, size: 32),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChart() {
    final Map<String, dynamic> byCategory = _statsData!['byCategory'] ?? {};
    if (byCategory.isEmpty) {
      return const SizedBox(height: 200, child: Center(child: Text('No data available')));
    }

    final colors = [AppTheme.primary, Colors.blue, Colors.orange, Colors.green, Colors.purple, Colors.teal];
    int colorIndex = 0;

    List<PieChartSectionData> sections = [];
    List<Widget> legends = [];

    byCategory.forEach((key, value) {
      final color = colors[colorIndex % colors.length];
      colorIndex++;
      
      sections.add(PieChartSectionData(
        color: color,
        value: (value as num).toDouble(),
        title: value.toString(),
        radius: 60,
        titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
      ));

      legends.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          children: [
            Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Text(key, style: const TextStyle(fontSize: 14)),
          ],
        ),
      ));
    });

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF2F2F2)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  sections: sections,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: legends,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSeasonChart() {
    final Map<String, dynamic> bySeason = _statsData!['bySeason'] ?? {};
    if (bySeason.isEmpty) {
      return const SizedBox(height: 200, child: Center(child: Text('No data available')));
    }

    final List<BarChartGroupData> barGroups = [];
    final List<String> labels = [];
    int i = 0;

    bySeason.forEach((key, value) {
      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: (value as num).toDouble(),
              color: AppTheme.primary,
              width: 20,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
            ),
          ],
        ),
      );
      labels.add(key);
      i++;
    });

    return Container(
      padding: const EdgeInsets.all(24),
      height: 250,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF2F2F2)),
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: (bySeason.values.isEmpty ? 10 : bySeason.values.map((v) => (v as num).toDouble()).reduce((a, b) => a > b ? a : b)) * 1.2,
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (double value, TitleMeta meta) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      labels[value.toInt()],
                      style: const TextStyle(color: AppTheme.secondaryText, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value % 1 != 0) return const SizedBox(); // Only show integers
                  return Text(value.toInt().toString(), style: const TextStyle(color: AppTheme.secondaryText, fontSize: 12));
                },
                reservedSize: 28,
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 1,
            getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey.withOpacity(0.2), strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          barGroups: barGroups,
        ),
      ),
    );
  }
}
