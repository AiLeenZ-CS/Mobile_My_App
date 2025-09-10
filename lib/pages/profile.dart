import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:my_app/config/config.dart';
import 'package:my_app/model/response/customer_idx_get_res.dart';
import 'package:http/http.dart' as http;
import 'package:my_app/pages/login.dart';

class ProfilePage extends StatefulWidget {
  final int idx;
  const ProfilePage({super.key, required this.idx});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<void> loadData;
  late CustomerIdxGetResponse customerIdxGetResponse;

  final TextEditingController nameCtl = TextEditingController();
  final TextEditingController phoneCtl = TextEditingController();
  final TextEditingController emailCtl = TextEditingController();
  final TextEditingController imageCtl = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadData = loadDataAsync();
  }

  Future<void> loadDataAsync() async {
    try {
      var config = await Configuration.getConfig();
      var url = config['apiEndpoint'];
      var res = await http.get(Uri.parse('$url/customers/${widget.idx}'));
      log('Profile Response: ${res.body}');

      if (res.statusCode == 200) {
        customerIdxGetResponse = customerIdxGetResponseFromJson(res.body);
        nameCtl.text = customerIdxGetResponse.fullname;
        phoneCtl.text = customerIdxGetResponse.phone;
        emailCtl.text = customerIdxGetResponse.email;
        imageCtl.text = customerIdxGetResponse.image;
      } else {
        throw Exception(
          'Failed to load profile data (Code: ${res.statusCode})',
        );
      }
    } catch (e) {
      log('Error loading profile data: $e');
      rethrow;
    }
  }

  void update() async {
    var config = await Configuration.getConfig();
    var url = config['apiEndpoint'];

    var json = {
      "fullname": nameCtl.text,
      "phone": phoneCtl.text,
      "email": emailCtl.text,
      "image": imageCtl.text,
    };
    try {
      var res = await http.put(
        Uri.parse('$url/customers/${widget.idx}'),
        headers: {"Content-Type": "application/json; charset=utf-8"},
        body: jsonEncode(json),
      );
      log(res.body);
      var result = jsonDecode(res.body);
      log(result['message']);
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('สำเร็จ'),
          content: const Text('บันทึกข้อมูลเรียบร้อย'),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('ปิด'),
            ),
          ],
        ),
      );
    } catch (err) {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('ผิดพลาด'),
          content: Text('บันทึกข้อมูลไม่สำเร็จ $err'),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('ปิด'),
            ),
          ],
        ),
      );
    }
  }

  void delete() async {
    try {
      var config = await Configuration.getConfig();
      var url = config['apiEndpoint'];
      var res = await http.delete(Uri.parse('$url/customers/${widget.idx}'));
      log('Delete Response: ${res.statusCode}');

      if (!mounted) return;

      if (res.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ยกเลิกสมาชิกเรียบร้อยแล้ว'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginPage()),
          (route) => false,
        );
      } else {
        var result = jsonDecode(res.body);
        _showErrorDialog('การยกเลิกสมาชิกผิดพลาด', result['message']);
      }
    } catch (err) {
      if (!mounted) return;
      _showErrorDialog(
        'เกิดข้อผิดพลาด',
        'ไม่สามารถเชื่อมต่อเพื่อยกเลิกสมาชิกได้: $err',
      );
    }
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('ยืนยันการยกเลิกสมาชิก'),
        content: const Text('คุณแน่ใจหรือไม่ว่าต้องการลบบัญชีนี้อย่างถาวร?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext); // Close the confirmation dialog
              delete(); // Proceed with deletion
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('ยืนยัน'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('ปิด'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ข้อมูลส่วนตัว'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'delete') {
                _showDeleteConfirmation();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: 'delete',
                child: Text('ยกเลิกสมาชิก'),
              ),
            ],
          ),
        ],
      ),
      body: FutureBuilder(
        future: loadData,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('เกิดข้อผิดพลาด: ${snapshot.error}'));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.grey.shade300,
                  backgroundImage: NetworkImage(customerIdxGetResponse.image),
                  onBackgroundImageError: (exception, stackTrace) {
                    log("Could not load image: $exception");
                  },
                  child: customerIdxGetResponse.image.isEmpty
                      ? const Icon(Icons.person, size: 60, color: Colors.white)
                      : null,
                ),
                const SizedBox(height: 24),
                _buildTextField(label: 'ชื่อ-นามสกุล', controller: nameCtl),
                _buildTextField(
                  label: 'หมายเลขโทรศัพท์',
                  controller: phoneCtl,
                  keyboardType: TextInputType.phone,
                ),
                _buildTextField(
                  label: 'อีเมล์',
                  controller: emailCtl,
                  keyboardType: TextInputType.emailAddress,
                ),
                _buildTextField(label: 'รูปภาพ', controller: imageCtl),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: update,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'บันทึกข้อมูล',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
