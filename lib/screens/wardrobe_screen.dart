import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:smart_wardrobe_app/providers/wardrobe_provider.dart';
import 'package:smart_wardrobe_app/models/clothing_item.dart';
import 'package:smart_wardrobe_app/theme/app_theme.dart';
import 'package:smart_wardrobe_app/screens/outfit_canvas_screen.dart';

class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({super.key});

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  String _selectedCategory = 'All';
  final List<String> _categories = ['All', 'Tops', 'Bottoms', 'Outerwear', 'Shoes'];

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WardrobeProvider>(context);
    final allItems = provider.items;

    List<ClothingItem> filteredItems = _selectedCategory == 'All'
        ? allItems
        : allItems.where((item) => item.category == _selectedCategory).toList();

    return Scaffold(
      body: Column(
        children: [
          const SizedBox(height: 48),
          _buildHeader(),
          const SizedBox(height: 16),
          _buildCategoryFilter(),
          Expanded(
            child: provider.isLoading 
                ? const Center(child: CircularProgressIndicator())
                : provider.error != null
                    ? Center(child: Text('Error: ${provider.error}'))
                    : RefreshIndicator(
                        onRefresh: provider.fetchItems,
                        child: _buildItemGrid(filteredItems),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const OutfitCanvasScreen()));
        },
        backgroundColor: AppTheme.primary,
        icon: const Icon(LucideIcons.scissors, color: Colors.white),
        label: const Text('Create Outfit', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.between,
        children: [
          const Text('My Wardrobe', 
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
          Row(
            children: [
              _buildIconButton(LucideIcons.search),
              const SizedBox(width: 12),
              _buildIconButton(LucideIcons.filter),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton(IconData icon) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFF2F2F2)),
      ),
      child: Icon(icon, size: 18, color: const Color(0xFF6B7280)),
    );
  }

  Widget _buildCategoryFilter() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => setState(() => _selectedCategory = cat),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.primary : Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: isSelected ? Colors.transparent : const Color(0xFFF2F2F2)),
                  boxShadow: isSelected ? [
                    BoxShadow(
                      color: AppTheme.primary.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    )
                  ] : null,
                ),
                child: Center(
                  child: Text(cat, 
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.secondaryText,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    )),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildItemGrid(List<ClothingItem> items) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.between,
            children: [
              Text('Total ${items.length} items', 
                style: const TextStyle(fontSize: 13, color: AppTheme.secondaryText, fontWeight: FontWeight.w500)),
              const Text('Sort by date', 
                style: TextStyle(fontSize: 12, color: Color(0xFFBCBCBC))),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.7,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return _buildItemCard(item);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildItemCard(ClothingItem item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Color(item.colorValue),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFF2F2F2).withOpacity(0.5)),
            ),
            child: Stack(
              children: [
                Center(
                  child: Icon(LucideIcons.shirt, 
                    size: 48, 
                    color: item.colorValue == 0xFF2D2D2D ? Colors.white24 : Colors.black12),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('Worn ${item.wears}x', 
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.text)),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(item.name, 
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.text),
          maxLines: 1,
          overflow: TextOverflow.ellipsis),
        Text(item.category, style: const TextStyle(fontSize: 12, color: AppTheme.secondaryText)),
      ],
    );
  }
}
