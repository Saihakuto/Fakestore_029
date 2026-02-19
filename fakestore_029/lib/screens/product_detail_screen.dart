import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';

class ProductDetailScreen extends StatelessWidget {
  final dynamic product; // รับข้อมูลสินค้ามาจากหน้า List

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();
    // แปลงราคาให้เป็น double เพื่อความชัวร์
    final double price = (product['price'] is int) 
        ? (product['price'] as int).toDouble() 
        : product['price'];

    return Scaffold(
      appBar: AppBar(title: Text(product['title'])),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Image.network(product['image'], height: 250, fit: BoxFit.contain),
            ),
            const SizedBox(height: 24),
            Text(
              product['title'],
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '\$${price.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 24, color: Colors.green, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'รายละเอียดสินค้า:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              product['description'],
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        child: FilledButton.icon(
          onPressed: () {
            cart.addItem(product['id'], product['title'], price, product['image']);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('เพิ่มลงตะกร้าแล้ว!'), duration: Duration(seconds: 1)),
            );
          },
          icon: const Icon(Icons.add_shopping_cart),
          label: const Padding(
            padding: EdgeInsets.all(12.0),
            child: Text('เพิ่มลงตะกร้า', style: TextStyle(fontSize: 18)),
          ),
        ),
      ),
    );
  }
}