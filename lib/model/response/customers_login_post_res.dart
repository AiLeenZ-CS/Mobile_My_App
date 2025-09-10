import 'dart:convert';

CustomerLoginPostResponse customerLoginPostResponseFromJson(String str) =>
    CustomerLoginPostResponse.fromJson(json.decode(str));

String customerLoginPostResponseToJson(CustomerLoginPostResponse data) =>
    json.encode(data.toJson());

class CustomerLoginPostResponse {
  String message;
  // ทำให้ Customer เป็น Nullable เพื่อรองรับกรณีที่ login ไม่สำเร็จ
  // และ server ไม่ส่งข้อมูล customer กลับมา
  Customer? customer;

  CustomerLoginPostResponse({
    required this.message,
    this.customer, // อัปเดต Constructor
  });

  factory CustomerLoginPostResponse.fromJson(Map<String, dynamic> json) =>
      CustomerLoginPostResponse(
        message: json["message"],
        // ตรวจสอบก่อนว่ามี key "customer" และไม่เป็น null หรือไม่
        customer: json["customer"] == null
            ? null
            : Customer.fromJson(json["customer"]),
      );

  Map<String, dynamic> toJson() => {
    "message": message,
    // จัดการกรณีที่ customer เป็น null ตอนแปลงกลับเป็น JSON
    "customer": customer?.toJson(),
  };
}

class Customer {
  int idx;
  String fullname;
  String phone;
  String email;
  String image;

  Customer({
    required this.idx,
    required this.fullname,
    required this.phone,
    required this.email,
    required this.image,
  });

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
    idx: json["idx"],
    fullname: json["fullname"],
    phone: json["phone"],
    email: json["email"],
    image: json["image"],
  );

  Map<String, dynamic> toJson() => {
    "idx": idx,
    "fullname": fullname,
    "phone": phone,
    "email": email,
    "image": image,
  };
}
