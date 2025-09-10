//my_app\lib\model\response\customers_register_post_res.dart
import 'dart:convert';

CustomerRegisterPostResponse customerRegisterPostResponseFromJson(String str) =>
    CustomerRegisterPostResponse.fromJson(json.decode(str));

String customerRegisterPostResponseToJson(CustomerRegisterPostResponse data) =>
    json.encode(data.toJson());

class CustomerRegisterPostResponse {
  String message;

  CustomerRegisterPostResponse({required this.message});

  factory CustomerRegisterPostResponse.fromJson(Map<String, dynamic> json) =>
      CustomerRegisterPostResponse(message: json["message"]);

  Map<String, dynamic> toJson() => {"message": message};
}
