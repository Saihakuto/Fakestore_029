import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:provider/provider.dart'; // 🟢 ต้อง import provider เพื่อใช้ในหน้านี้
import '../login/login_screen.dart';
import '../providers/cart_provider.dart'; // 🟢 import cart provider
import 'product_detail_screen.dart';
import 'cart_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  // ฟังก์ชันดึงข้อมูลสินค้าจาก API (เหมือนเดิม)
  Future<List<dynamic>> fetchProducts() async {
    final response =
        await http.get(Uri.parse('https://fakestoreapi.com/products'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load products');
    }
  }

  @override
  Widget build(BuildContext context) {
    // 🟢 เรียกใช้ CartProvider เพื่อเตรียมฟังก์ชันกดเพิ่มลงตะกร้า
    final cart = context.read<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('รายการสินค้า'),
        actions: [
          // ปุ่มไปหน้าตะกร้าสินค้า
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => const CartScreen()));
            },
          ),
          // ปุ่ม Logout
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()));
            },
          )
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: fetchProducts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData ||
              snapshot.data == null ||
              snapshot.data!.isEmpty) {
            return const Center(child: Text('ไม่มีรายการสินค้า'));
          }

          final products = snapshot.data!;

          // 🟢 เปลี่ยนจาก ListView เป็น GridView
          return GridView.builder(
            padding: const EdgeInsets.all(10),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // จำนวนคอลัมน์ (2 แถวแนวตั้ง)
              childAspectRatio: 0.75, // อัตราส่วน กว้าง:สูง (ยิ่งน้อยยิ่งสูง)
              crossAxisSpacing: 10, // ระยะห่างแนวนอน
              mainAxisSpacing: 10, // ระยะห่างแนวตั้ง
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              // แปลงราคาให้เป็น double เสมอ
              final double price = (product['price'] is int)
                  ? (product['price'] as int).toDouble()
                  : product['price'];

              // 🟢 ออกแบบ Card ใหม่สำหรับ GridView
              return Card(
                elevation: 2,
                child: InkWell(
                  onTap: () {
                    // กดที่การ์ดเพื่อไปดูรายละเอียด (เหมือนเดิม)
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ProductDetailScreen(product: product),
                      ),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. ส่วนรูปภาพ (ให้ขยายเต็มพื้นที่ด้านบน)
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(8.0),
                          width: double.infinity,
                          child: Image.network(
                            product['image'],
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      // 2. ส่วนเนื้อหา Text และ ปุ่ม
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product['title'],
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '\$${price.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                // 🟢 ปุ่มกดเพิ่มลงตะกร้าทันที
                                IconButton(
                                  icon: const Icon(Icons.add_shopping_cart, color: Colors.deepPurple),
                                  onPressed: () {
                                    // เรียกฟังก์ชัน addItem จาก Provider
                                    cart.addItem(product['id'], product['title'],
                                        price, product['image']);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('เพิ่มลงตะกร้าแล้ว!'),
                                        duration: Duration(seconds: 1),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}