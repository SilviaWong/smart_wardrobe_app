import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:smart_wardrobe_app/models/clothing_item.dart';
import 'package:smart_wardrobe_app/providers/wardrobe_provider.dart';
import 'package:smart_wardrobe_app/theme/app_theme.dart';

class CanvasItem {
  final ClothingItem clothingItem;
  double scale;
  double rotation;
  Offset offset;

  CanvasItem({
    required this.clothingItem,
    this.scale = 1.0,
    this.rotation = 0.0,
    this.offset = Offset.zero,
  });
}

class OutfitCanvasScreen extends StatefulWidget {
  const OutfitCanvasScreen({super.key});

  @override
  State<OutfitCanvasScreen> createState() => _OutfitCanvasScreenState();
}

class _OutfitCanvasScreenState extends State<OutfitCanvasScreen> {
  final List<CanvasItem> _canvasItems = [];
  final TextEditingController _nameController = TextEditingController(text: 'My Outfit');

  void _showItemPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildItemPickerSheet(),
    );
  }

  Widget _buildItemPickerSheet() {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      minChildSize: 0.3,
      builder: (_, controller) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
              ),
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Select Items to Add', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              Expanded(
                child: Consumer<WardrobeProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading) return const Center(child: CircularProgressIndicator());
                    if (provider.items.isEmpty) return const Center(child: Text('No items in wardrobe.'));

                    return GridView.builder(
                      controller: controller,
                      padding: const EdgeInsets.all(16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: provider.items.length,
                      itemBuilder: (context, index) {
                        final item = provider.items[index];
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _canvasItems.add(CanvasItem(
                                clothingItem: item,
                                offset: Offset(MediaQuery.of(context).size.width / 2 - 50, MediaQuery.of(context).size.height / 3),
                              ));
                            });
                            Navigator.pop(context);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: Color(item.colorValue),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Center(child: Icon(LucideIcons.shirt, color: Colors.black54)),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _saveOutfit() async {
    final provider = Provider.of<WardrobeProvider>(context, listen: false);
    
    List<Map<String, dynamic>> mappedItems = _canvasItems.asMap().entries.map((entry) {
      int idx = entry.key;
      CanvasItem cItem = entry.value;
      return {
        "itemId": cItem.clothingItem.id,
        "zIndex": idx,
        "scale": cItem.scale,
        "rotation": cItem.rotation,
        "offsetX": cItem.offset.dx,
        "offsetY": cItem.offset.dy,
      };
    }).toList();

    Map<String, dynamic> outfitData = {
      "name": _nameController.text,
      "compositeImageUrl": "https://dummyimage.com/600x800/faf9f6/000000.png&text=Outfit",
      "season": "All Season",
      "items": mappedItems
    };

    bool success = await provider.saveOutfit(outfitData);
    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Outfit saved!'), backgroundColor: Colors.green));
        Navigator.pop(context);
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to save outfit'), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Light canvas background
      appBar: AppBar(
        title: TextField(
          controller: _nameController,
          decoration: const InputDecoration(border: InputBorder.none, hintText: 'Name your outfit'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(LucideIcons.save, color: AppTheme.primary), onPressed: _saveOutfit),
        ],
      ),
      body: Stack(
        children: [
          // The Canvas
          SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: Stack(
              children: _canvasItems.map((cItem) {
                return Positioned(
                  left: cItem.offset.dx,
                  top: cItem.offset.dy,
                  child: GestureDetector(
                    onScaleUpdate: (details) {
                      setState(() {
                        cItem.offset += details.focalPointDelta;
                        if (details.scale != 1.0) {
                          cItem.scale = (cItem.scale * details.scale).clamp(0.5, 3.0);
                        }
                        if (details.rotation != 0.0) {
                          cItem.rotation += details.rotation;
                        }
                      });
                    },
                    child: Transform(
                      transform: Matrix4.identity()
                        ..scale(cItem.scale)
                        ..rotateZ(cItem.rotation),
                      alignment: Alignment.center,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Color(cItem.clothingItem.colorValue),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, spreadRadius: 2),
                          ],
                        ),
                        child: Stack(
                          children: [
                            const Center(child: Icon(LucideIcons.shirt, size: 40, color: Colors.black54)),
                            Positioned(
                              right: -5,
                              top: -5,
                              child: GestureDetector(
                                onTap: () => setState(() => _canvasItems.remove(cItem)),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                  child: const Icon(Icons.close, size: 16, color: Colors.red),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          
          // Instruction overlay if empty
          if (_canvasItems.isEmpty)
            const Center(
              child: Text('Tap + to add items to your canvas.\nUse two fingers to scale and rotate.', 
                textAlign: TextAlign.center, 
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showItemPicker,
        backgroundColor: AppTheme.primary,
        child: const Icon(LucideIcons.plus, color: Colors.white),
      ),
    );
  }
}
