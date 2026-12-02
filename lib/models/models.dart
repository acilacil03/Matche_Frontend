// ==========================================
// ALL DATA MODELS FOR MATCHÉ APPLICATION
// ==========================================

// 1. USER MODEL
class UserModel {
  final int id;
  final String name;
  final String email;
  final String role; // 'admin' atau 'customer'
  final String? photoUrl;
  final String? photoPublicId;
  final String? token;
  final String? createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.photoUrl,
    this.photoPublicId,
    this.token,
    this.createdAt,
  });

  bool get isAdmin => role.toLowerCase() == 'admin';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'customer',
      photoUrl: json['photo_url'],
      photoPublicId: json['photo_public_id'],
      token: json['token'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'photo_url': photoUrl,
      'photo_public_id': photoPublicId,
      if (token != null) 'token': token,
      if (createdAt != null) 'created_at': createdAt,
    };
  }

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? role,
    String? photoUrl,
    String? photoPublicId,
    String? token,
    String? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      photoUrl: photoUrl ?? this.photoUrl,
      photoPublicId: photoPublicId ?? this.photoPublicId,
      token: token ?? this.token,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

// 2. CATEGORY MODEL
class CategoryModel {
  final int id;
  final String name;
  final String? description;
  final int productCount;
  final String? createdAt;

  CategoryModel({
    required this.id,
    required this.name,
    this.description,
    this.productCount = 0,
    this.createdAt,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final count = json['product_count'] ?? json['total_products'];
    return CategoryModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? '',
      description: json['description'],
      productCount: count != null
          ? (count is int ? count : int.tryParse(count.toString()) ?? 0)
          : 0,
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'product_count': productCount,
      'created_at': createdAt,
    };
  }
}

// 3. PRODUCT MODEL
class ProductModel {
  final int id;
  final int categoryId;
  final String? categoryName;
  final String name;
  final String? description;
  final double price;
  final String? imageUrl;
  final bool isBestSeller;
  final String? createdAt;

  ProductModel({
    required this.id,
    required this.categoryId,
    this.categoryName,
    required this.name,
    this.description,
    required this.price,
    this.imageUrl,
    this.isBestSeller = false,
    this.createdAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      categoryId: json['category_id'] is int
          ? json['category_id']
          : int.tryParse(json['category_id'].toString()) ?? 0,
      categoryName: json['category_name'],
      name: json['name'] ?? '',
      description: json['description'],
      price: json['price'] != null
          ? double.tryParse(json['price'].toString()) ?? 0.0
          : 0.0,
      imageUrl: json['image_url'],
      isBestSeller: json['is_best_seller'] == 1 ||
          json['is_best_seller'] == true ||
          json['is_best_seller'] == '1',
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'category_name': categoryName,
      'name': name,
      'description': description,
      'price': price,
      'image_url': imageUrl,
      'is_best_seller': isBestSeller ? 1 : 0,
      'created_at': createdAt,
    };
  }

  ProductModel copyWith({
    int? id,
    int? categoryId,
    String? categoryName,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    bool? isBestSeller,
  }) {
    return ProductModel(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      isBestSeller: isBestSeller ?? this.isBestSeller,
      createdAt: createdAt,
    );
  }
}

// 4. CART MODEL
class CartItem {
  final ProductModel product;
  int quantity;
  String? notes;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.notes,
  });

  double get subtotal => product.price * quantity;

  Map<String, dynamic> toOrderItemJson() {
    return {
      'product_id': product.id,
      'quantity': quantity,
    };
  }
}

// 5. ORDER ITEM MODEL
class OrderItemModel {
  final int id;
  final int orderId;
  final int productId;
  final String productName;
  final String? imageUrl;
  final int quantity;
  final double unitPrice;
  final double subtotal;

  OrderItemModel({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.productName,
    this.imageUrl,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    final priceVal = json['unit_price'] ?? json['price'];
    return OrderItemModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      orderId: json['order_id'] is int ? json['order_id'] : int.tryParse(json['order_id'].toString()) ?? 0,
      productId: json['product_id'] is int ? json['product_id'] : int.tryParse(json['product_id'].toString()) ?? 0,
      productName: json['product_name'] ?? 'Produk MATCHÉ',
      imageUrl: json['image_url'],
      quantity: json['quantity'] is int ? json['quantity'] : int.tryParse(json['quantity'].toString()) ?? 1,
      unitPrice: priceVal != null ? double.tryParse(priceVal.toString()) ?? 0.0 : 0.0,
      subtotal: json['subtotal'] != null ? double.tryParse(json['subtotal'].toString()) ?? 0.0 : 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'product_id': productId,
      'product_name': productName,
      'image_url': imageUrl,
      'quantity': quantity,
      'unit_price': unitPrice,
      'subtotal': subtotal,
    };
  }
}

// 6. ORDER MODEL
class OrderModel {
  final int id;
  final String orderNumber;
  final int userId;
  final String? customerName;
  final String? customerEmail;
  final String? customerPhoto;
  final double totalPrice;
  final String status;
  final String paymentMethod;
  final String deliveryType;
  final String? deliveryAddress;
  final String? notes;
  final String? createdAt;
  final int itemCount;
  final List<OrderItemModel> items;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.userId,
    this.customerName,
    this.customerEmail,
    this.customerPhoto,
    required this.totalPrice,
    required this.status,
    required this.paymentMethod,
    required this.deliveryType,
    this.deliveryAddress,
    this.notes,
    this.createdAt,
    this.itemCount = 0,
    this.items = const [],
  });

  String get statusDisplay {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Menunggu';
      case 'processing':
        return 'Diproses';
      case 'ready':
        return 'Siap Diambil';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    var rawItems = json['items'];
    List<OrderItemModel> itemList = [];
    if (rawItems is List) {
      itemList = rawItems.map((e) => OrderItemModel.fromJson(e)).toList();
    }

    final rawStatus = json['order_status'] ?? json['status'] ?? 'pending';
    final rawCustomerName = json['customer_name'] ?? json['user_name'];
    final rawCustomerEmail = json['customer_email'] ?? json['user_email'];
    final rawAddress = json['shipping_address'] ?? json['delivery_address'] ?? 'Ambil di Gerai MATCHÉ';
    final rawTotalItems = json['total_items'] ?? json['item_count'];

    int parsedItemCount = 0;
    if (rawTotalItems != null) {
      parsedItemCount = rawTotalItems is int
          ? rawTotalItems
          : int.tryParse(rawTotalItems.toString()) ?? itemList.length;
    } else {
      parsedItemCount = itemList.isNotEmpty
          ? itemList.fold<int>(0, (sum, it) => sum + it.quantity)
          : 1;
    }

    return OrderModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      orderNumber: json['order_number'] ?? '',
      userId: json['user_id'] is int ? json['user_id'] : int.tryParse(json['user_id'].toString()) ?? 0,
      customerName: rawCustomerName,
      customerEmail: rawCustomerEmail,
      customerPhoto: json['customer_photo'],
      totalPrice: json['total_price'] != null ? double.tryParse(json['total_price'].toString()) ?? 0.0 : 0.0,
      status: rawStatus.toString(),
      paymentMethod: json['payment_method'] ?? 'cash',
      deliveryType: json['delivery_type'] ?? 'Takeaway',
      deliveryAddress: rawAddress,
      notes: json['notes'],
      createdAt: json['created_at'],
      itemCount: parsedItemCount,
      items: itemList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_number': orderNumber,
      'user_id': userId,
      'customer_name': customerName,
      'customer_email': customerEmail,
      'total_price': totalPrice,
      'status': status,
      'payment_method': paymentMethod,
      'delivery_type': deliveryType,
      'delivery_address': deliveryAddress,
      'notes': notes,
      'created_at': createdAt,
      'items': items.map((e) => e.toJson()).toList(),
    };
  }

  OrderModel copyWith({
    int? id,
    String? orderNumber,
    int? userId,
    String? customerName,
    String? customerEmail,
    String? customerPhoto,
    double? totalPrice,
    String? status,
    String? paymentMethod,
    String? deliveryType,
    String? deliveryAddress,
    String? notes,
    String? createdAt,
    int? itemCount,
    List<OrderItemModel>? items,
  }) {
    return OrderModel(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      userId: userId ?? this.userId,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      customerPhoto: customerPhoto ?? this.customerPhoto,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      deliveryType: deliveryType ?? this.deliveryType,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      itemCount: itemCount ?? this.itemCount,
      items: items ?? this.items,
    );
  }
}
