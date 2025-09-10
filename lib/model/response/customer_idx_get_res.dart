// To parse this JSON data, do
//
//     final customerIdxGetResponse = customerIdxGetResponseFromJson(jsonString);

import 'dart:convert';

CustomerIdxGetResponse customerIdxGetResponseFromJson(String str) =>
    CustomerIdxGetResponse.fromJson(json.decode(str));

String customerIdxGetResponseToJson(CustomerIdxGetResponse data) =>
    json.encode(data.toJson());

class CustomerIdxGetResponse {
  final int idx;
  final String fullname;
  final String email;
  final String phone;
  final String image;

  CustomerIdxGetResponse({
    required this.idx,
    required this.fullname,
    required this.email,
    required this.phone,
    required this.image,
  });

  factory CustomerIdxGetResponse.fromJson(Map<String, dynamic> json) =>
      CustomerIdxGetResponse(
        idx: json["idx"],
        fullname: json["fullname"],
        email: json["email"],
        phone: json["phone"],
        image: json["image"],
      );

  Map<String, dynamic> toJson() => {
    "idx": idx,
    "fullname": fullname,
    "email": email,
    "phone": phone,
    "image": image,
  };
}
