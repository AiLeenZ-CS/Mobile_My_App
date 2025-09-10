// trip_detail_get_res.dart
import 'dart:convert';

TripDetailGetResponse tripDetailGetResponseFromJson(String str) =>
    TripDetailGetResponse.fromJson(json.decode(str));

String tripDetailGetResponseToJson(TripDetailGetResponse data) =>
    json.encode(data.toJson());

class TripDetailGetResponse {
  final int idx;
  final String name;
  final String coverimage;
  final String detail;
  final int price;
  final int duration;
  final String destinationZone;

  TripDetailGetResponse({
    required this.idx,
    required this.name,
    required this.coverimage,
    required this.detail,
    required this.price,
    required this.duration,
    required this.destinationZone,
  });

  factory TripDetailGetResponse.fromJson(Map<String, dynamic> json) =>
      TripDetailGetResponse(
        idx: json["idx"],
        name: json["name"],
        coverimage: json["coverimage"],
        detail: json["detail"],
        price: json["price"],
        duration: json["duration"],
        destinationZone: json["destination_zone"] ?? json["destinationZone"],
      );

  Map<String, dynamic> toJson() => {
    "idx": idx,
    "name": name,
    "coverimage": coverimage,
    "detail": detail,
    "price": price,
    "duration": duration,
    "destination_zone": destinationZone,
  };
}
