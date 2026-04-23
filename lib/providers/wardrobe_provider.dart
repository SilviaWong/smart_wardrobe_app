import 'package:flutter/material.dart';
import 'package:smart_wardrobe_app/models/clothing_item.dart';
import 'package:smart_wardrobe_app/services/api_service.dart';

class WardrobeProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<ClothingItem> _items = [];
  bool _isLoading = false;
  String? _error;

  List<ClothingItem> get items => _items;
  List<ClothingItem> get idleItems => _items.where((item) => item.lastWornDays >= 180).toList();
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchItems() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/clothes', queryParameters: {'size': 100});
      if (response.statusCode == 200) {
        final List data = response.data['data']['items'];
        _items = data.map((json) => ClothingItem.fromJson(json)).toList();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logWear(int itemId) async {
    try {
      await _apiService.post('/wears', data: {
        'itemId': itemId,
        'date': DateTime.now().toIso8601String().split('T')[0],
      });
      // Refresh list to update wear counts
      await fetchItems();
    } catch (e) {
      debugPrint('Error logging wear: $e');
    }
  }

  Future<bool> addClothingItem(Map<String, dynamic> itemData, String? imagePath) async {
    _isLoading = true;
    notifyListeners();

    try {
      String? imageUrl;
      if (imagePath != null) {
        final uploadRes = await _apiService.uploadFile('/files', imagePath);
        if (uploadRes.statusCode == 200) {
          imageUrl = uploadRes.data['data']['url'];
        }
      }

      itemData['imageUrl'] = imageUrl;

      final res = await _apiService.post('/clothes', data: itemData);
      if (res.statusCode == 200) {
        await fetchItems();
        return true;
      }
      return false;
    } catch (e) {
      _error = e.toString();
      debugPrint('Error adding item: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> fetchStats() async {
    try {
      final response = await _apiService.get('/stats');
      if (response.statusCode == 200) {
        return response.data['data'];
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching stats: $e');
      return null;
    }
  }

  Future<bool> saveOutfit(Map<String, dynamic> outfitData) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _apiService.post('/outfits', data: outfitData);
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error saving outfit: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteItem(int itemId) async {
    try {
      final response = await _apiService.delete('/clothes/$itemId');
      if (response.statusCode == 200) {
        // Remove from local list to avoid extra fetch, or just fetch again
        _items.removeWhere((item) => item.id == itemId);
        notifyListeners();
        return true;
      }
      return false;
    } catch(e) {
      debugPrint('Error deleting item: $e');
      return false;
    }
  }
}
