import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:my_app/config/config.dart';
import 'package:my_app/model/request/customers_login_post_req.dart';
import 'package:my_app/model/response/customers_login_post_res.dart';
import 'package:my_app/pages/register.dart';
import 'package:my_app/pages/showtrip.dart';
import 'package:http/http.dart' as http;

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String _textMessage = '';
  final _phoneCtl = TextEditingController();
  final _passwordCtl = TextEditingController();

  String? _url;
  bool _isLoadingConfig = true;
  bool _isLoggingIn = false;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    try {
      final config = await Configuration.getConfig();
      if (mounted) {
        setState(() {
          _url = config['apiEndpoint'];
          _isLoadingConfig = false;
        });
        log("Configuration loaded: $_url");
      }
    } catch (e) {
      log("Error loading config: $e");
      if (mounted) {
        setState(() {
          _textMessage = "ไม่สามารถโหลดไฟล์ตั้งค่าได้: $e";
          _isLoadingConfig = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingConfig) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                _textMessage.isEmpty ? 'กำลังโหลดการตั้งค่า...' : _textMessage,
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 30),
            InkWell(
              onTap: _isLoggingIn ? null : login,
              child: Image.asset('assets/images/puket.png'),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(
                "หมายเลขโทรศัพท์",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _phoneCtl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(
                "รหัสผ่าน",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _passwordCtl,
                obscureText: true,
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _isLoggingIn ? null : register,
                    child: const Text(
                      'ลงทะเบียนใหม่',
                      style: TextStyle(color: Colors.deepPurple),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _isLoggingIn ? null : login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                    ),
                    child: _isLoggingIn
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.0,
                            ),
                          )
                        : const Text(
                            'เข้าสู่ระบบ',
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (_textMessage.isNotEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    _textMessage,
                    style: TextStyle(
                      fontSize: 16,
                      color: _textMessage.contains('สำเร็จ')
                          ? Colors.green
                          : Colors.red,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void register() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegisterPage()),
    );
  }

  Future<void> login() async {
    log('Login function called');
    setState(() {
      _isLoggingIn = true;
      _textMessage = '';
    });

    if (_url == null || _url!.isEmpty) {
      log('API endpoint URL is not configured.');
      setState(() {
        _textMessage = 'การตั้งค่าเซิร์ฟเวอร์ไม่ถูกต้อง';
        _isLoggingIn = false;
      });
      return;
    }

    final phone = _phoneCtl.text.trim();
    final password = _passwordCtl.text;

    if (phone.isEmpty || password.isEmpty) {
      setState(() {
        _textMessage = 'กรุณากรอกเบอร์โทรศัพท์และรหัสผ่าน';
        _isLoggingIn = false;
      });
      return;
    }

    CustomerLoginPostRequest req = CustomerLoginPostRequest(
      phone: phone,
      password: password,
    );
    log('Request JSON: ${customerLoginPostRequestToJson(req)}');

    try {
      final response = await http.post(
        Uri.parse("$_url/customers/login"),
        headers: {"Content-Type": "application/json; charset=utf-8"},
        body: customerLoginPostRequestToJson(req),
      );

      log("Response status: ${response.statusCode}");
      log("Response body: ${response.body}");

      if (response.statusCode == 200) {
        final loginRes = customerLoginPostResponseFromJson(
          utf8.decode(response.bodyBytes),
        );
        if (loginRes.customer != null) {
          log("เข้าสู่ระบบสำเร็จ: ${loginRes.customer!.fullname}");
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => ShowTripPage(cid: loginRes.customer!.idx),
              ),
            );
          }
        } else {
          setState(() {
            _textMessage = loginRes.message;
          });
        }
      } else {
        setState(() {
          _textMessage =
              'เบอร์โทรศัพท์หรือรหัสผ่านไม่ถูกต้อง (code: ${response.statusCode})';
        });
      }
    } on SocketException catch (e) {
      log('SocketException: $e');
      setState(() {
        _textMessage =
            'ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้ กรุณาตรวจสอบการเชื่อมต่ออินเทอร์เน็ตและที่อยู่เซิร์ฟเวอร์';
      });
    } catch (e) {
      log('เกิดข้อผิดพลาดทั่วไป: $e');
      setState(() {
        _textMessage = 'เกิดข้อผิดพลาดที่ไม่คาดคิด: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoggingIn = false;
        });
      }
    }
  }
}
