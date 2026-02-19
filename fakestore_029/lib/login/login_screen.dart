import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../admin/admin_screen.dart';
// 👇 อย่าลืมตรวจสอบ path ให้ตรงกับไฟล์ ProductListScreen ของคุณนะครับ
import '../screens/product_list_screen.dart'; 

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final usernameCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  bool isLoading = false;
  bool _isObscure = true;

  void _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => isLoading = true);

    try {
      // 1. ดึงข้อมูล Users ทั้งหมดจาก API เพื่อมาเช็ก
      final response = await http.get(Uri.parse('https://fakestoreapi.com/users'));
      if (response.statusCode == 200) {
        final List<dynamic> users = json.decode(response.body);
        
        // 2. ค้นหา User ที่กรอก Username และ Password ตรงกัน
        var matchedUser;
        for (var user in users) {
          if (user['username'] == usernameCtrl.text && user['password'] == passwordCtrl.text) {
            matchedUser = user;
            break;
          }
        }

        if (!mounted) return;

        // 3. เงื่อนไขการเข้าระบบ
        if (matchedUser != null) {
          final userId = matchedUser['id'];
          
          if (userId == 1) {
            // ถ้าเป็น user id = 1 ให้เป็น Admin (ไปหน้าจัดการข้อมูล)
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const AdminScreen()),
            );
          } else {
            // ถ้า id อื่นๆ ให้ไปหน้า Product List ธรรมดา (ไม่เห็นหน้าจัดการ User)
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const ProductListScreen()),
            );
          }
        } else {
          // หาไม่เจอ = รหัสผิด
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Username หรือ Password ไม่ถูกต้อง!')),
          );
          
          // 🟢 เคลียร์ข้อมูลในช่องกรอกให้ว่างเปล่าทันที 🟢
          usernameCtrl.clear();
          passwordCtrl.clear();
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('เกิดข้อผิดพลาด: $e')),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    usernameCtrl.dispose();
    passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.storefront, size: 80, color: Colors.deepPurple),
                const SizedBox(height: 24),
                TextFormField(
                  controller: usernameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (v) => v!.isEmpty ? 'Please enter username' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: passwordCtrl,
                  obscureText: _isObscure,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isObscure ? Icons.visibility_off : Icons.visibility,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          _isObscure = !_isObscure; // สลับค่าเพื่อเปิด/ปิดรหัสผ่าน
                        });
                      },
                    ),
                  ),
                  validator: (v) => v!.isEmpty ? 'Please enter password' : null,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton.icon(
                    onPressed: isLoading ? null : _login,
                    icon: isLoading 
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.login),
                    label: Text(isLoading ? 'กำลังเข้าสู่ระบบ...' : 'Login', style: const TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}