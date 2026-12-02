// lib/models/models.dart  (Student 1)
String str(dynamic v) => v == null ? '' : v.toString();
double toDouble(dynamic v) => double.tryParse(str(v)) ?? 0;
int toInt(dynamic v) => int.tryParse(str(v)) ?? 0;

class Vitrine {
  final String id, name, description, logoUrl, phone, email, address;
  final bool isActive;
  Vitrine({required this.id, required this.name, required this.description,
      required this.logoUrl, required this.phone, required this.email,
      required this.address, required this.isActive});
  factory Vitrine.fromJson(Map<String, dynamic> j) => Vitrine(
        id: str(j['id']),
        name: str(j['name']),
        description: str(j['description']),
        logoUrl: str(j['logo_url']),
        phone: str(j['contact_phone']),
        email: str(j['contact_email']),
        address: str(j['address']),
        isActive: j['is_active'] == true,
      );
}

class ProductCategory { // not 'Category': Flutter already has a class with that name
  final String id, name, description;
  ProductCategory({required this.id, required this.name, required this.description});
  factory ProductCategory.fromJson(Map<String, dynamic> j) => ProductCategory(
      id: str(j['id']), name: str(j['name']), description: str(j['description']));
}

class Product {
  final String id, categoryId, name, description, imageUrl, categoryName;
  final double price;
  final bool isAvailable;
  Product({required this.id, required this.categoryId, required this.name,
      required this.description, required this.imageUrl, required this.categoryName,
      required this.price, required this.isAvailable});
  factory Product.fromJson(Map<String, dynamic> j) {
    final cat = j['category'];
    return Product(
      id: str(j['id']),
      categoryId: str(j['category_id']),
      name: str(j['name']),
      description: str(j['description']),
      imageUrl: str(j['image_url']),
      categoryName: cat is Map ? str(cat['name']) : '',
      price: toDouble(j['price']),
      isAvailable: j['is_available'] == true,
    );
  }
}

class CartItem {
  final String itemId, productId, name, imageUrl;
  final double price, subtotal;
  final int quantity;
  final bool isAvailable;
  CartItem({required this.itemId, required this.productId, required this.name,
      required this.imageUrl, required this.price, required this.subtotal,
      required this.quantity, required this.isAvailable});
  factory CartItem.fromJson(Map<String, dynamic> j) => CartItem(
        itemId: str(j['item_id']),
        productId: str(j['product_id']),
        name: str(j['name']),
        imageUrl: str(j['image_url']),
        price: toDouble(j['price']),
        subtotal: toDouble(j['subtotal']),
        quantity: toInt(j['quantity']),
        isAvailable: j['is_available'] != false,
      );
}

class Cart {
  final String cartId;
  final int totalItems;
  final double totalPrice;
  final List<CartItem> items;
  Cart({required this.cartId, required this.totalItems, required this.totalPrice,
      required this.items});
  factory Cart.empty() => Cart(cartId: '', totalItems: 0, totalPrice: 0, items: []);
  factory Cart.fromJson(Map<String, dynamic> j) {
    final raw = j['items'];
    return Cart(
      cartId: str(j['cart_id']),
      totalItems: toInt(j['total_items']),
      totalPrice: toDouble(j['total_price']),
      items: (raw is List ? raw : [])
          .map((e) => CartItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class OrderItem {
  final String productName;
  final double unitPrice, subtotal;
  final int quantity;
  OrderItem({required this.productName, required this.unitPrice,
      required this.subtotal, required this.quantity});
  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
        productName: str(j['product_name']),
        unitPrice: toDouble(j['unit_price']),
        quantity: toInt(j['quantity']),
        subtotal: j['subtotal'] != null
            ? toDouble(j['subtotal'])
            : toDouble(j['unit_price']) * toInt(j['quantity']),
      );
}

class Order {
  final String id, status;
  final double totalAmount;
  final DateTime? createdAt;
  final List<OrderItem> items;
  Order({required this.id, required this.status, required this.totalAmount,
      required this.createdAt, required this.items});

  // Works for both the orders table (order_items) and the submit_order RPC (items).
  factory Order.fromJson(Map<String, dynamic> j) {
    final raw = j['order_items'] ?? j['items'];
    return Order(
      id: str(j['id'] ?? j['order_id']),
      status: str(j['status']).isEmpty ? 'Pending' : str(j['status']),
      totalAmount: toDouble(j['total_amount']),
      createdAt: DateTime.tryParse(str(j['created_at']))?.toLocal(),
      items: (raw is List ? raw : [])
          .map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  String get shortId => id.length > 8 ? id.substring(0, 8).toUpperCase() : id;

  Order copyWith({String? status}) => Order(id: id, status: status ?? this.status,
      totalAmount: totalAmount, createdAt: createdAt, items: items);
}
