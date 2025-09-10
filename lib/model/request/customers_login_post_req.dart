// To parse this JSON data, do
//
//     final customerLoginPostRequest = customerLoginPostRequestFromJson(jsonString);

import 'dart:convert';

// ฟังก์ชันสำหรับแปลง JSON String เป็น Object
CustomerLoginPostRequest customerLoginPostRequestFromJson(String str) =>
    CustomerLoginPostRequest.fromJson(json.decode(str));

// ฟังก์ชันสำหรับแปลง Object เป็น JSON String
String customerLoginPostRequestToJson(CustomerLoginPostRequest data) =>
    json.encode(data.toJson());

class CustomerLoginPostRequest {
  final String phone;
  final String password;

  CustomerLoginPostRequest({required this.phone, required this.password});

  // Factory constructor สำหรับสร้าง instance จาก Map (JSON)
  factory CustomerLoginPostRequest.fromJson(Map<String, dynamic> json) =>
      CustomerLoginPostRequest(
        phone: json["phone"],
        password: json["password"],
      );

  // เมธอดสำหรับแปลง Object เป็น Map เพื่อให้ง่ายต่อการแปลงเป็น JSON
  Map<String, dynamic> toJson() => {"phone": phone, "password": password};
}
