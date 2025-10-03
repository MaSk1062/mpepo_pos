import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../models/category.dart' as app_models;
import '../services/api_service.dart';

class ProductProvider with ChangeNotifier {
  final ApiService _apiService;

  List<Product> _products = [];
  List<app_models.Category> _categories = [];
  bool _isLoading = false;
  String? _error;
  int? _selectedCategoryId;

  ProductProvider(this._apiService);

  List<Product> get products => _products;
  List<app_models.Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int? get selectedCategoryId => _selectedCategoryId;

  List<Product> get filteredProducts {
    if (_selectedCategoryId == null) {
      return _products.where((p) => p.isAvailable).toList();
    }
    return _products
        .where((p) => p.isAvailable && p.categoryId == _selectedCategoryId)
        .toList();
  }

  List<Product> get availableProducts {
    return _products.where((p) => p.isAvailable && p.isInStock).toList();
  }

  Future<void> loadProducts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.getProducts();
      _products = (response['products'] as List<dynamic>)
          .map((json) => Product.fromJson(json))
          .toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCategories() async {
    try {
      final response = await _apiService.getCategories();
      _categories = (response['categories'] as List<dynamic>)
          .map((json) => app_models.Category.fromJson(json))
          .toList();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadProduct(int productId) async {
    try {
      final response = await _apiService.getProduct(productId);
      final product = Product.fromJson(response['product']);
      
      // Update the product in the list
      final index = _products.indexWhere((p) => p.id == productId);
      if (index != -1) {
        _products[index] = product;
      } else {
        _products.add(product);
      }
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void setSelectedCategory(int? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void clearSelectedCategory() {
    _selectedCategoryId = null;
    notifyListeners();
  }

  Product? getProductById(int id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Product> searchProducts(String query) {
    if (query.isEmpty) return filteredProducts;
    
    return filteredProducts.where((product) {
      return product.name.toLowerCase().contains(query.toLowerCase()) ||
             (product.description?.toLowerCase().contains(query.toLowerCase()) ?? false);
    }).toList();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> refreshProducts() async {
    await loadProducts();
  }
}
