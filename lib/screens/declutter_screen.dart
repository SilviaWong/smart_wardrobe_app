import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:smart_wardrobe_app/providers/wardrobe_provider.dart';
import 'package:smart_wardrobe_app/models/clothing_item.dart';
import 'package:smart_wardrobe_app/theme/app_theme.dart';

class DeclutterScreen extends StatefulWidget {
  const DeclutterScreen({super.key});

  @override
  State<DeclutterScreen> createState() => _DeclutterScreenState();
}

class _DeclutterScreenState extends State<DeclutterScreen> {
  List<ClothingItem> _items = [];
  bool _isFinished = false;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WardrobeProvider>(context);
    
    if (!_isFinished) {
      _items = provider.idleItems;
      if (_items.isEmpty && !provider.isLoading) {
        _isFinished = true;
      }
    }

    if (_isFinished || _items.isEmpty) {
      return _buildEmptyState();
    }

    return Scaffold(
      body: Column(
        children: [
          const SizedBox(height: 64),
          _buildHeader(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
              child: CardSwiper(
                cardsCount: _items.length,
                onSwipe: (previousIndex, currentIndex, direction) => _onSwipe(previousIndex, currentIndex, direction, provider),
                onEnd: () => setState(() => _isFinished = true),
                numberOfCardsDisplayed: _items.length > 1 ? 2 : 1,
                backCardOffset: const Offset(0, 40),
                padding: EdgeInsets.zero,
                cardBuilder: (context, index, horizontalThresholdPercentage, verticalThresholdPercentage) {
                  return _buildCard(_items[index]);
                },
              ),
            ),
          ),
          _buildActionButtons(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        const Text('Declutter Review', 
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
        const SizedBox(height: 4),
        Text('${_items.length} items not worn for over 180 days', 
          style: const TextStyle(fontSize: 14, color: AppTheme.secondaryText)),
      ],
    );
  }

  Widget _buildCard(ClothingItem item) {
    final double cpw = item.price! / (item.wears == 0 ? 1 : item.wears);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(color: const Color(0xFFF2F2F2)),
      ),
      child: Column(
        children: [
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Color(item.colorValue).withOpacity(0.3),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: const Icon(LucideIcons.shirt, size: 80, color: Color(0xFFBCB1A1)),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildInfoTag('Last worn', '${item.lastWornDays} days ago'),
                      _buildInfoTag('Wears', '${item.wears} times'),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAF9F6),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Cost Per Wear (CPW)', style: TextStyle(fontSize: 12, color: AppTheme.secondaryText)),
                        Text('¥${cpw.toStringAsFixed(2)}', 
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTag(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.secondaryText)),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 60),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildRoundButton(LucideIcons.trash2, Colors.red.withOpacity(0.1), Colors.red, 'Discard'),
          _buildRoundButton(LucideIcons.heart, Colors.green.withOpacity(0.1), Colors.green, 'Keep'),
        ],
      ),
    );
  }

  Widget _buildRoundButton(IconData icon, Color bg, Color iconColor, String label) {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 28),
        ),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: iconColor)),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: const BoxDecoration(
                  color: Color(0xFFF0FDF4),
                  shape: BoxShape.circle,
                ),
                child: const Icon(LucideIcons.heart, size: 48, color: AppTheme.primary),
              ),
              const SizedBox(height: 24),
              const Text('All Done!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('You have reviewed all idle items.\nYour wardrobe is healthy.', 
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: AppTheme.secondaryText)),
            ],
          ),
        ),
      ),
    );
  }

  bool _onSwipe(int previousIndex, int? currentIndex, CardSwiperDirection direction, WardrobeProvider provider) {
    debugPrint('Swiped ${direction.name}');
    final item = _items[previousIndex];
    if (direction == CardSwiperDirection.left) {
      provider.deleteItem(item.id);
    }
    return true;
  }
}
