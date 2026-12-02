import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/models.dart';
import '../services/api_services.dart';

// ==========================================
// 1. AUTH PROVIDER
// ==========================================
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final ProfileService _profileService = ProfileService();

  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;

  Future<bool> checkAuthStatus() async {
    try {
      _user = await _authService.getMe();
      notifyListeners();
      return _user != null;
    } catch (_) {
      _user = null;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await _authService.login(email: email, password: password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    XFile? photo,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await _authService.register(
        name: name,
        email: email,
        password: password,
        photo: photo,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }

  Future<bool> updateProfile(String name, String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _profileService.updateProfile(name: name, email: email);
      _user = updated.copyWith(token: _user?.token);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePhoto(XFile photo) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _profileService.updateProfilePhoto(photo);
      _user = updated.copyWith(token: _user?.token);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}

// ==========================================
// 2. CART PROVIDER
// ==========================================
class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;
  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);
  int get totalItemCount => itemCount;
  double get totalAmount => _items.fold(0.0, (sum, item) => sum + item.subtotal);
  double get totalPrice => totalAmount;
  bool get isEmpty => _items.isEmpty;

  void addItem(ProductModel product, {int quantity = 1, String? notes}) {
    final index = _items.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      _items[index].quantity += quantity;
      if (notes != null && notes.isNotEmpty) {
        _items[index].notes = notes;
      }
    } else {
      _items.add(
        CartItem(
          product: product,
          quantity: quantity,
          notes: notes,
        ),
      );
    }
    notifyListeners();
  }

  void updateQuantity(int productId, int newQuantity) {
    if (newQuantity <= 0) {
      removeItem(productId);
    } else {
      final index = _items.indexWhere((item) => item.product.id == productId);
      if (index >= 0) {
        _items[index].quantity = newQuantity;
        notifyListeners();
      }
    }
  }

  void incrementQuantity(int productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      _items[index].quantity++;
      notifyListeners();
    }
  }

  void decrementQuantity(int productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
        notifyListeners();
      } else {
        removeItem(productId);
      }
    }
  }

  void removeItem(int productId) {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  void removeFromCart(int productId) => removeItem(productId);

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  List<Map<String, dynamic>> toOrderItems() {
    return _items.map((item) => item.toOrderItemJson()).toList();
  }
}

// ==========================================
// 3. CATEGORY PROVIDER
// ==========================================
class CategoryProvider extends ChangeNotifier {
  final CategoryService _categoryService = CategoryService();

  List<CategoryModel> _categories = [];
  int? _selectedCategoryId;
  bool _isLoading = false;
  String? _errorMessage;

  List<CategoryModel> get categories => _categories;
  int? get selectedCategoryId => _selectedCategoryId;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void selectCategory(int? id) {
    _selectedCategoryId = id;
    notifyListeners();
  }

  Future<void> fetchCategories() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _categories = await _categoryService.getCategories();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createCategory(String name, String? description) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newCat = await _categoryService.createCategory(
        name: name,
        description: description,
      );
      _categories.add(newCat);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateCategory(int id, String name, String? description) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _categoryService.updateCategory(
        id,
        name: name,
        description: description,
      );
      final index = _categories.indexWhere((c) => c.id == id);
      if (index >= 0) {
        _categories[index] = updated;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteCategory(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _categoryService.deleteCategory(id);
      _categories.removeWhere((c) => c.id == id);
      if (_selectedCategoryId == id) {
        _selectedCategoryId = null;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}

// ==========================================
// 4. PRODUCT PROVIDER
// ==========================================
class ProductProvider extends ChangeNotifier {
  final ProductService _productService = ProductService();

  List<ProductModel> _products = [];
  List<ProductModel> _bestSellers = [];
  ProductModel? _selectedProduct;
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  List<ProductModel> get products => _products;
  List<ProductModel> get bestSellers => _bestSellers;
  ProductModel? get selectedProduct => _selectedProduct;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> fetchProducts({
    String? search,
    int? categoryId,
    bool? isBestSeller,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await _productService.getProducts(
        search: search ?? (_searchQuery.isNotEmpty ? _searchQuery : null),
        categoryId: categoryId,
        isBestSeller: isBestSeller,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchBestSellers() async {
    try {
      final list = await _productService.getProducts();
      final flagged = list.where((p) => p.isBestSeller).toList();
      _bestSellers = flagged.isNotEmpty ? flagged : list.take(4).toList();
      notifyListeners();
    } catch (_) {}
  }

  Future<ProductModel?> getProductById(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final product = await _productService.getProductById(id);
      _selectedProduct = product;
      _isLoading = false;
      notifyListeners();
      return product;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> createProduct({
    required String name,
    required int categoryId,
    required double price,
    String? description,
    bool isBestSeller = false,
    XFile? image,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newProd = await _productService.createProduct(
        name: name,
        categoryId: categoryId,
        price: price,
        description: description,
        isBestSeller: isBestSeller,
        image: image,
      );
      _products.insert(0, newProd);
      if (newProd.isBestSeller) {
        _bestSellers.insert(0, newProd);
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProduct(
    int id, {
    String? name,
    int? categoryId,
    double? price,
    String? description,
    bool? isBestSeller,
    XFile? image,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _productService.updateProduct(
        id,
        name: name,
        categoryId: categoryId,
        price: price,
        description: description,
        isBestSeller: isBestSeller,
        image: image,
      );
      final index = _products.indexWhere((p) => p.id == id);
      if (index >= 0) {
        _products[index] = updated;
      }
      final bsIndex = _bestSellers.indexWhere((p) => p.id == id);
      if (bsIndex >= 0) {
        if (updated.isBestSeller) {
          _bestSellers[bsIndex] = updated;
        } else {
          _bestSellers.removeAt(bsIndex);
        }
      } else if (updated.isBestSeller) {
        _bestSellers.insert(0, updated);
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProduct(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _productService.deleteProduct(id);
      _products.removeWhere((p) => p.id == id);
      _bestSellers.removeWhere((p) => p.id == id);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}

// ==========================================
// 5. ORDER PROVIDER
// ==========================================
class OrderProvider extends ChangeNotifier {
  final OrderService _orderService = OrderService();

  List<OrderModel> _myOrders = [];
  List<OrderModel> _allOrders = [];
  OrderModel? _selectedOrder;
  String _selectedStatusFilter = 'all';
  bool _isLoading = false;
  String? _errorMessage;

  List<OrderModel> get myOrders => _myOrders;
  List<OrderModel> get orders => _myOrders;
  List<OrderModel> get allOrders => _allOrders;
  OrderModel? get selectedOrder => _selectedOrder;
  String get selectedStatusFilter => _selectedStatusFilter;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void setStatusFilter(String status) {
    _selectedStatusFilter = status;
    notifyListeners();
  }

  Future<void> fetchMyOrders({String? status}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _myOrders = await _orderService.getMyOrders(
        status: status ?? (_selectedStatusFilter != 'all' ? _selectedStatusFilter : null),
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAllOrders({String? status}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allOrders = await _orderService.getAllOrders(
        status: status ?? (_selectedStatusFilter != 'all' ? _selectedStatusFilter : null),
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<OrderModel?> fetchOrderDetail(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final order = await _orderService.getOrderById(id);
      _selectedOrder = order;
      _isLoading = false;
      notifyListeners();
      return order;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<OrderModel?> createOrder({
    required List<Map<String, dynamic>> items,
    required String deliveryType,
    String? deliveryAddress,
    required String paymentMethod,
    String? notes,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final order = await _orderService.createOrder(
        items: items,
        deliveryType: deliveryType,
        deliveryAddress: deliveryAddress,
        paymentMethod: paymentMethod,
        notes: notes,
      );
      _myOrders.insert(0, order);
      _isLoading = false;
      notifyListeners();
      return order;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> updateOrderStatus(int id, String newStatus) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _orderService.updateOrderStatus(id, newStatus);
      final index = _allOrders.indexWhere((o) => o.id == id);
      if (index >= 0) {
        _allOrders[index] = updated;
      }
      final myIndex = _myOrders.indexWhere((o) => o.id == id);
      if (myIndex >= 0) {
        _myOrders[myIndex] = updated;
      }
      if (_selectedOrder?.id == id) {
        _selectedOrder = updated;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
