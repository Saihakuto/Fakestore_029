import 'package:flutter/material.dart';
import '../login/login_screen.dart';
import '../screens/user_list_screen.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              // กด Logout แล้วกลับไปหน้า Login
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome, Admin!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            // ปุ่มกดไปหน้ารายชื่อ Users
Card(
              elevation: 4,
              child: ListTile(
                leading: const Icon(Icons.people, size: 40, color: Colors.deepPurple),
                title: const Text('Manage Users'),
                subtitle: const Text('ดูรายชื่อ เพิ่ม ลบ แก้ไข ข้อมูลผู้ใช้งาน'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  // 👇 เพิ่มโค้ด 4 บรรทัดนี้เข้าไปครับ 👇
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const UserListScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}