import 'package:flutter/material.dart';

// โมเดลเก็บข้อมูลสินค้าแต่ละชิ้นในตะกร้า
class CartItem {
  final int id;
  final String title;
  final double price;
  final String image;
  int quantity;

  CartItem({
    required this.id,
    required this.title,
    required this.price,
    required this.image,
    this.quantity = 1,
  });

  // คำนวณราคาสินค้า x จำนวน
  double get totalItemPrice => price * quantity;
}

class CartProvider with ChangeNotifier {
  final Map<int, CartItem> _items = {};

  Map<int, CartItem> get items => _items;

  // จำนวนรายการสินค้าทั้งหมดในตะกร้า
  int get itemCount => _items.length;

  // คำนวณราคารวมทั้งหมดในตะกร้า
  double get totalAmount {
    var total = 0.0;
    _items.forEach((key, item) {
      total += item.price * item.quantity;
    });
    return total;
  }

  // เพิ่มสินค้าลงตะกร้า (ถ้ามีอยู่แล้วให้ +1)
  void addItem(int productId, String title, double price, String image) {
    if (_items.containsKey(productId)) {
      _items.update(
        productId,
        (existingItem) => CartItem(
          id: existingItem.id,
          title: existingItem.title,
          price: existingItem.price,
          image: existingItem.image,
          quantity: existingItem.quantity + 1, // เพิ่มจำนวน
        ),
      );
    } else {
      _items.putIfAbsent(
        productId,
        () => CartItem(
          id: productId,
          title: title,
          price: price,
          image: image,
          quantity: 1,
        ),
      );
    }
    notifyListeners();
  }

  // ลบจำนวนสินค้าทีละ 1 (ถ้าเหลือ 1 แล้วกดลบ จะเอาออกจากตะกร้าเลย)
  void removeSingleItem(int productId) {
    if (!_items.containsKey(productId)) return;

    if (_items[productId]!.quantity > 1) {
      _items.update(
        productId,
        (existingItem) => CartItem(
          id: existingItem.id,
          title: existingItem.title,
          price: existingItem.price,
          image: existingItem.image,
          quantity: existingItem.quantity - 1, // ลดจำนวน
        ),
      );
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  // เอาสินค้าชิ้นนี้ออกจากตะกร้าไปเลย
  void removeItem(int productId) {
    _items.remove(productId);
    notifyListeners();
  }
}