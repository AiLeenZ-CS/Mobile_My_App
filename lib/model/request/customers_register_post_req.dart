//my_app\lib\model\request\customers_register_post_req.dart
import 'dart:convert';

CustomerRegisterPostRequest customerRegisterPostRequestFromJson(String str) =>
    CustomerRegisterPostRequest.fromJson(json.decode(str));

String customerRegisterPostRequestToJson(CustomerRegisterPostRequest data) =>
    json.encode(data.toJson());

class CustomerRegisterPostRequest {
  String fullname;
  String phone;
  String email;
  String password;
  String? image;

  CustomerRegisterPostRequest({
    required this.fullname,
    required this.phone,
    required this.email,
    required this.password,
    this.image,
  });

  factory CustomerRegisterPostRequest.fromJson(Map<String, dynamic> json) =>
      CustomerRegisterPostRequest(
        fullname: json["fullname"],
        phone: json["phone"],
        email: json["email"],
        password: json["password"],
        image: json["image"],
      );

  Map<String, dynamic> toJson() => {
    "fullname": fullname,
    "phone": phone,
    "email": email,
    "password": password,
    "image": image,
  };
}
