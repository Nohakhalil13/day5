import 'package:flutter/material.dart';
import '../api/api_services.dart';

class ProductProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List products = [];
  List categories = [];
  bool isLoading = false;

  // جلب الأقسام
  Future<void> getCategories() async {
    final response = await _apiService.getCategories();
    categories = response.data;
    notifyListeners();
  }

  // جلب المنتجات (بفلتر أو بدون)
  Future<void> getProducts({String? category}) async {
    isLoading = true;
    notifyListeners();
    try {
      final response = (category == null) 
          ? await _apiService.getProducts() 
          : await _apiService.getProductsByCategory(category);
      products = response.data['products'];
    } catch (e) {
      print(e);
    }
    isLoading = false;
    notifyListeners();
  }
}