import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../config/app_config.dart';
import '../models/models.dart';

// ==========================================
// 1. CORE API SERVICE (HTTP CLIENT & JWT)
// ==========================================
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late Dio dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const String _tokenKey = 'matche_jwt_token';

  ApiService._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) {
          String errorMessage = 'Terjadi kesalahan sistem.';
          if (error.response?.data != null && error.response?.data is Map) {
            final data = error.response?.data as Map;
            if (data['message'] != null) {
              errorMessage = data['message'].toString();
            } else if (data['errors'] != null && data['errors'] is List) {
              final list = data['errors'] as List;
              if (list.isNotEmpty && list.first['message'] != null) {
                errorMessage = list.first['message'].toString();
              }
            }
          } else if (error.type == DioExceptionType.connectionTimeout ||
              error.type == DioExceptionType.receiveTimeout) {
            errorMessage = 'Koneksi ke server timeout. Periksa internet atau backend.';
          } else if (error.type == DioExceptionType.connectionError) {
            errorMessage = 'Tidak dapat terhubung ke server backend MATCHÉ di ${ApiConfig.baseUrl}.';
          }
          return handler.reject(
            DioException(
              requestOptions: error.requestOptions,
              response: error.response,
              type: error.type,
              error: errorMessage,
            ),
          );
        },
      ),
    );
  }

  String? _inMemoryToken;

  Future<void> saveToken(String token) async {
    _inMemoryToken = token;
    try {
      await _storage.write(key: _tokenKey, value: token);
    } catch (e) {
      debugPrint('FlutterSecureStorage write notice: $e');
    }
  }

  Future<String?> getToken() async {
    if (_inMemoryToken != null && _inMemoryToken!.isNotEmpty) {
      return _inMemoryToken;
    }
    try {
      _inMemoryToken = await _storage.read(key: _tokenKey);
      return _inMemoryToken;
    } catch (e) {
      debugPrint('FlutterSecureStorage read notice: $e');
      return _inMemoryToken;
    }
  }

  Future<void> deleteToken() async {
    _inMemoryToken = null;
    try {
      await _storage.delete(key: _tokenKey);
    } catch (e) {
      debugPrint('FlutterSecureStorage delete notice: $e');
    }
  }

  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}

// ==========================================
// 2. AUTH SERVICE
// ==========================================
class AuthService {
  final ApiService _api = ApiService();

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    XFile? photo,
  }) async {
    try {
      dynamic data;
      if (photo != null) {
        final Uint8List bytes = await photo.readAsBytes();
        data = FormData.fromMap({
          'name': name,
          'email': email,
          'password': password,
          'photo': MultipartFile.fromBytes(bytes, filename: photo.name),
        });
      } else {
        data = {
          'name': name,
          'email': email,
          'password': password,
        };
      }

      final response = await _api.dio.post(ApiConfig.register, data: data);
      final user = UserModel.fromJson(response.data['data']['user']);
      final token = response.data['data']['token'];
      if (token != null) {
        await _api.saveToken(token);
      }
      return user.copyWith(token: token);
    } on DioException catch (e) {
      throw e.error?.toString() ?? e.message ?? 'Registrasi gagal.';
    } catch (e) {
      throw e.toString();
    }
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _api.dio.post(
        ApiConfig.login,
        data: {'email': email, 'password': password},
      );
      final user = UserModel.fromJson(response.data['data']['user']);
      final token = response.data['data']['token'];
      if (token != null) {
        await _api.saveToken(token);
      }
      return user.copyWith(token: token);
    } on DioException catch (e) {
      throw e.error?.toString() ?? e.message ?? 'Login gagal.';
    } catch (e) {
      throw e.toString();
    }
  }

  Future<UserModel?> getMe() async {
    try {
      final token = await _api.getToken();
      if (token == null || token.isEmpty) return null;
      final response = await _api.dio.get(ApiConfig.me);
      return UserModel.fromJson(response.data['data']).copyWith(token: token);
    } catch (_) {
      return null;
    }
  }

  Future<void> logout() async {
    await _api.deleteToken();
  }
}

// ==========================================
// 3. PRODUCT SERVICE
// ==========================================
class ProductService {
  final ApiService _api = ApiService();

  Future<List<ProductModel>> getProducts({
    String? search,
    int? categoryId,
    bool? isBestSeller,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (search != null && search.trim().isNotEmpty) {
        queryParams['search'] = search.trim();
      }
      if (categoryId != null && categoryId > 0) {
        queryParams['category_id'] = categoryId;
      }
      if (isBestSeller != null) {
        queryParams['is_best_seller'] = isBestSeller ? '1' : '0';
      }

      final response = await _api.dio.get(
        ApiConfig.products,
        queryParameters: queryParams,
      );
      final list = response.data['data'] as List;
      return list.map((json) => ProductModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw e.error?.toString() ?? e.message ?? 'Gagal memuat produk.';
    } catch (e) {
      throw e.toString();
    }
  }

  Future<ProductModel> getProductById(int id) async {
    try {
      final response = await _api.dio.get(ApiConfig.productDetail(id));
      return ProductModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw e.error?.toString() ?? e.message ?? 'Gagal memuat detail produk.';
    } catch (e) {
      throw e.toString();
    }
  }

  Future<ProductModel> createProduct({
    required String name,
    required int categoryId,
    required double price,
    String? description,
    bool isBestSeller = false,
    XFile? image,
  }) async {
    try {
      final map = <String, dynamic>{
        'name': name,
        'category_id': categoryId,
        'price': price,
        'description': description ?? '',
        'is_best_seller': isBestSeller ? 1 : 0,
      };

      if (image != null) {
        final Uint8List bytes = await image.readAsBytes();
        map['image'] = MultipartFile.fromBytes(bytes, filename: image.name);
      }

      final response = await _api.dio.post(
        ApiConfig.products,
        data: FormData.fromMap(map),
      );
      return ProductModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw e.error?.toString() ?? e.message ?? 'Gagal menambah produk.';
    } catch (e) {
      throw e.toString();
    }
  }

  Future<ProductModel> updateProduct(
    int id, {
    String? name,
    int? categoryId,
    double? price,
    String? description,
    bool? isBestSeller,
    XFile? image,
  }) async {
    try {
      final map = <String, dynamic>{};
      if (name != null) map['name'] = name;
      if (categoryId != null) map['category_id'] = categoryId;
      if (price != null) map['price'] = price;
      if (description != null) map['description'] = description;
      if (isBestSeller != null) map['is_best_seller'] = isBestSeller ? 1 : 0;

      if (image != null) {
        final Uint8List bytes = await image.readAsBytes();
        map['image'] = MultipartFile.fromBytes(bytes, filename: image.name);
      }

      final response = await _api.dio.put(
        ApiConfig.productDetail(id),
        data: FormData.fromMap(map),
      );
      return ProductModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw e.error?.toString() ?? e.message ?? 'Gagal memperbarui produk.';
    } catch (e) {
      throw e.toString();
    }
  }

  Future<void> deleteProduct(int id) async {
    try {
      await _api.dio.delete(ApiConfig.productDetail(id));
    } on DioException catch (e) {
      throw e.error?.toString() ?? e.message ?? 'Gagal menghapus produk.';
    } catch (e) {
      throw e.toString();
    }
  }
}

// ==========================================
// 4. CATEGORY SERVICE
// ==========================================
class CategoryService {
  final ApiService _api = ApiService();

  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await _api.dio.get(ApiConfig.categories);
      final list = response.data['data'] as List;
      return list.map((json) => CategoryModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw e.error?.toString() ?? e.message ?? 'Gagal memuat kategori.';
    } catch (e) {
      throw e.toString();
    }
  }

  Future<CategoryModel> getCategoryById(int id) async {
    try {
      final response = await _api.dio.get(ApiConfig.categoryDetail(id));
      return CategoryModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw e.error?.toString() ?? e.message ?? 'Gagal memuat detail kategori.';
    } catch (e) {
      throw e.toString();
    }
  }

  Future<CategoryModel> createCategory({
    required String name,
    String? description,
  }) async {
    try {
      final response = await _api.dio.post(
        ApiConfig.categories,
        data: {'name': name, 'description': description},
      );
      return CategoryModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw e.error?.toString() ?? e.message ?? 'Gagal membuat kategori.';
    } catch (e) {
      throw e.toString();
    }
  }

  Future<CategoryModel> updateCategory(
    int id, {
    required String name,
    String? description,
  }) async {
    try {
      final response = await _api.dio.put(
        ApiConfig.categoryDetail(id),
        data: {'name': name, 'description': description},
      );
      return CategoryModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw e.error?.toString() ?? e.message ?? 'Gagal memperbarui kategori.';
    } catch (e) {
      throw e.toString();
    }
  }

  Future<void> deleteCategory(int id) async {
    try {
      await _api.dio.delete(ApiConfig.categoryDetail(id));
    } on DioException catch (e) {
      throw e.error?.toString() ?? e.message ?? 'Gagal menghapus kategori.';
    } catch (e) {
      throw e.toString();
    }
  }
}

// ==========================================
// 5. ORDER SERVICE
// ==========================================
class OrderService {
  final ApiService _api = ApiService();

  Future<OrderModel> createOrder({
    required List<Map<String, dynamic>> items,
    required String deliveryType,
    String? deliveryAddress,
    required String paymentMethod,
    String? notes,
  }) async {
    try {
      String normalizedPayment = paymentMethod.toLowerCase().trim();
      if (normalizedPayment.contains('transfer') || normalizedPayment == 'transfer bank') {
        normalizedPayment = 'bank_transfer';
      } else if (normalizedPayment.contains('wallet')) {
        normalizedPayment = 'e_wallet';
      } else if (normalizedPayment == 'qris') {
        normalizedPayment = 'qris';
      } else {
        normalizedPayment = 'cash';
      }

      final finalAddress = (deliveryAddress != null && deliveryAddress.trim().isNotEmpty)
          ? deliveryAddress.trim()
          : 'Ambil di Gerai MATCHÉ ($deliveryType)';

      final response = await _api.dio.post(
        ApiConfig.orders,
        data: {
          'items': items,
          'delivery_type': deliveryType,
          'delivery_address': finalAddress,
          'shipping_address': finalAddress,
          'payment_method': normalizedPayment,
          'notes': notes,
        },
      );
      return OrderModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw e.error?.toString() ?? e.message ?? 'Gagal membuat pesanan.';
    } catch (e) {
      throw e.toString();
    }
  }

  Future<List<OrderModel>> getMyOrders({String? status}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (status != null && status != 'all') {
        queryParams['status'] = status;
      }

      final response = await _api.dio.get(
        ApiConfig.myOrders,
        queryParameters: queryParams,
      );

      final list = response.data['data'] as List;
      return list.map((json) => OrderModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw e.error?.toString() ?? e.message ?? 'Gagal memuat riwayat pesanan.';
    } catch (e) {
      throw e.toString();
    }
  }

  Future<List<OrderModel>> getAllOrders({String? status}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (status != null && status != 'all') {
        queryParams['status'] = status;
      }

      final response = await _api.dio.get(
        ApiConfig.orders,
        queryParameters: queryParams,
      );

      final list = response.data['data'] as List;
      return list.map((json) => OrderModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw e.error?.toString() ?? e.message ?? 'Gagal memuat daftar pesanan admin.';
    } catch (e) {
      throw e.toString();
    }
  }

  Future<OrderModel> getOrderById(int id) async {
    try {
      final response = await _api.dio.get(ApiConfig.orderDetail(id));
      return OrderModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw e.error?.toString() ?? e.message ?? 'Gagal memuat detail pesanan.';
    } catch (e) {
      throw e.toString();
    }
  }

  Future<OrderModel> updateOrderStatus(int id, String status) async {
    try {
      final response = await _api.dio.patch(
        ApiConfig.updateOrderStatus(id),
        data: {
          'order_status': status,
          'status': status,
        },
      );
      return OrderModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw e.error?.toString() ?? e.message ?? 'Gagal memperbarui status pesanan.';
    } catch (e) {
      throw e.toString();
    }
  }
}

// ==========================================
// 6. PROFILE SERVICE & USERS
// ==========================================
class ProfileService {
  final ApiService _api = ApiService();

  Future<UserModel> getProfile() async {
    try {
      final response = await _api.dio.get(ApiConfig.profile);
      return UserModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw e.error?.toString() ?? e.message ?? 'Gagal memuat profil.';
    } catch (e) {
      throw e.toString();
    }
  }

  Future<UserModel> updateProfile({
    required String name,
    required String email,
  }) async {
    try {
      final response = await _api.dio.put(
        ApiConfig.profile,
        data: {'name': name, 'email': email},
      );
      return UserModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw e.error?.toString() ?? e.message ?? 'Gagal memperbarui profil.';
    } catch (e) {
      throw e.toString();
    }
  }

  Future<UserModel> updateProfilePhoto(XFile photo) async {
    try {
      final Uint8List bytes = await photo.readAsBytes();
      final formData = FormData.fromMap({
        'photo': MultipartFile.fromBytes(bytes, filename: photo.name),
      });

      final response = await _api.dio.put(
        ApiConfig.updatePhoto,
        data: formData,
      );
      return UserModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw e.error?.toString() ?? e.message ?? 'Gagal mengunggah foto profil.';
    } catch (e) {
      throw e.toString();
    }
  }

  Future<List<UserModel>> getAllUsers() async {
    try {
      final response = await _api.dio.get(ApiConfig.users);
      final list = response.data['data'] as List;
      return list.map((json) => UserModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw e.error?.toString() ?? e.message ?? 'Gagal memuat daftar pelanggan.';
    } catch (e) {
      throw e.toString();
    }
  }

  Future<List<UserModel>> getUsers() => getAllUsers();
}
