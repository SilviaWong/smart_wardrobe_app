import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:smart_wardrobe_app/models/clothing_item.dart';
import 'package:smart_wardrobe_app/providers/wardrobe_provider.dart';
import 'package:smart_wardrobe_app/theme/app_theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WardrobeProvider>(context);
    final allItems = provider.items;
    final idleItems = provider.idleItems;

    ClothingItem? todaysPick;
    if (allItems.isNotEmpty) {
      todaysPick = allItems.first;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 48), // Space for status bar
          _buildHeader(),
          const SizedBox(height: 32),
          if (todaysPick != null) _buildTodayRecommendation(todaysPick, context),
          if (todaysPick != null) const SizedBox(height: 32),
          _buildStatsGrid(allItems.length, idleItems.length),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.between,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(LucideIcons.mapPin, size: 14, color: AppTheme.secondaryText),
                const SizedBox(width: 4),
                Text('Los Angeles', style: TextStyle(color: AppTheme.secondaryText, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 4),
            const Text('Good morning, Sarah', 
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                const Icon(LucideIcons.cloud, size: 24, color: Color(0xFF6B7280)),
                const SizedBox(width: 8),
                const Text('18°C', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              ],
            ),
            const Text('A bit chilly, perfect for a trench coat', 
              style: TextStyle(fontSize: 12, color: AppTheme.secondaryText)),
          ],
        ),
      ],
    );
  }

  Widget _buildTodayRecommendation(ClothingItem item, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.between,
          children: [
            const Text('Today\'s Pick', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextButton(
              onPressed: () {},
              child: Row(
                children: [
                  const Text('View all', style: TextStyle(color: AppTheme.secondaryText, fontSize: 13)),
                  const Icon(LucideIcons.chevronRight, size: 16, color: AppTheme.secondaryText),
                ],
              ),
            ),
          ],
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  width: 100,
                  height: 125,
                  decoration: BoxDecoration(
                    color: Color(item.colorValue),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(LucideIcons.shirt, size: 40, color: Color(0xFFBCB1A1)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(item.category, 
                          style: const TextStyle(color: Color(0xFFB45309), fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(height: 8),
                      Text(item.name, 
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text('Last worn ${item.lastWornDays} days ago', 
                        style: const TextStyle(fontSize: 12, color: AppTheme.secondaryText)),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () async {
                          await Provider.of<WardrobeProvider>(context, listen: false).logWear(item.id);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Logged to calendar!'), backgroundColor: Colors.green));
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          minimumSize: const Size(double.infinity, 36),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Log to Calendar', style: TextStyle(fontSize: 13)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(int totalItems, int idleCount) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      children: [
        _buildStatCard('Wardrobe Size', '$totalItems Items', LucideIcons.pieChart, const Color(0xFF8C7A6B)),
        _buildStatCard('Idle Warnings', '$idleCount Items', LucideIcons.bell, const Color(0xFFF97316)),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text(title, style: const TextStyle(fontSize: 12, color: AppTheme.secondaryText)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
