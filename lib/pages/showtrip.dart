import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:my_app/config/config.dart';
import 'package:my_app/model/response/trip_get_res.dart';
import 'package:my_app/pages/login.dart';
import 'package:my_app/pages/profile.dart';
import 'package:my_app/pages/trip.dart';

class ShowTripPage extends StatefulWidget {
  final int cid;
  const ShowTripPage({super.key, required this.cid});

  @override
  State<ShowTripPage> createState() => _ShowTripPageState();
}

class _ShowTripPageState extends State<ShowTripPage> {
  late Future<List<TripGetResponse>> _tripsFuture;
  final List<TripGetResponse> _allTrips = [];
  List<TripGetResponse> _filteredTrips = [];

  final List<Map<String, String>> _categories = [
    {'display': 'ทั้งหมด', 'value': 'ทั้งหมด'},
    {'display': 'เอเชีย', 'value': 'เอเชีย'},
    {'display': 'ยุโรป', 'value': 'ยุโรป'},
    {'display': 'อาเซียน', 'value': 'อาเซียน_GROUP'},
  ];
  int _selectedCategoryIndex = 0;

  @override
  void initState() {
    super.initState();
    _tripsFuture = _fetchTrips();
  }

  Future<List<TripGetResponse>> _fetchTrips() async {
    try {
      final config = await Configuration.getConfig();
      final url = config['apiEndpoint'];
      if (url == null || url.isEmpty) {
        throw Exception('API endpoint is not configured.');
      }
      final response = await http.get(Uri.parse('$url/trips'));
      if (response.statusCode == 200) {
        final trips = tripGetResponseFromJson(response.body);
        _allTrips.clear();
        _allTrips.addAll(trips);
        _filterTrips();
        log("Fetched ${_allTrips.length} trips successfully.");
        return trips;
      } else {
        throw Exception('Failed to load trips (Code: ${response.statusCode})');
      }
    } on SocketException {
      throw Exception('ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้');
    } catch (e) {
      log("Error fetching trips: $e");
      rethrow;
    }
  }

  void _filterTrips({int? newIndex}) {
    if (newIndex != null) {
      _selectedCategoryIndex = newIndex;
    }
    final selectedCategoryValue = _categories[_selectedCategoryIndex]['value']!;

    setState(() {
      if (selectedCategoryValue == 'ทั้งหมด') {
        _filteredTrips = List.from(_allTrips);
      } else if (selectedCategoryValue == 'อาเซียน_GROUP') {
        _filteredTrips = _allTrips
            .where(
              (trip) =>
                  trip.destinationZone == 'เอเชียตะวันออกเฉียงใต้' ||
                  trip.destinationZone == 'ประเทศไทย',
            )
            .toList();
      } else {
        _filteredTrips = _allTrips
            .where((trip) => trip.destinationZone == selectedCategoryValue)
            .toList();
      }
    });
  }

  Future<void> _refreshData() async {
    setState(() {
      _tripsFuture = _fetchTrips();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('รายการทริป'),
        automaticallyImplyLeading: false,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'profile') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfilePage(idx: widget.cid),
                  ),
                );
              } else if (value == 'logout') {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                  (Route<dynamic> route) => false,
                );
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: 'profile',
                child: Text('ข้อมูลส่วนตัว'),
              ),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Text('ออกจากระบบ'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFilterButtons(),
          const SizedBox(height: 10),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildFilterButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 16, top: 12),
          child: Text(
            'ปลายทาง',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: List.generate(_categories.length, (index) {
              return Padding(
                padding: const EdgeInsets.all(2.0),
                child: FilledButton(
                  onPressed: () => _filterTrips(newIndex: index),
                  style: FilledButton.styleFrom(
                    backgroundColor: _selectedCategoryIndex == index
                        ? Theme.of(context).primaryColor
                        : Colors.grey[300],
                    foregroundColor: _selectedCategoryIndex == index
                        ? Colors.white
                        : Colors.black87,
                  ),
                  child: Text(_categories[index]['display']!),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    return FutureBuilder<List<TripGetResponse>>(
      future: _tripsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('${snapshot.error}', textAlign: TextAlign.center),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _refreshData,
                    child: const Text('ลองอีกครั้ง'),
                  ),
                ],
              ),
            ),
          );
        }
        if (snapshot.hasData) {
          return RefreshIndicator(
            onRefresh: _refreshData,
            child: _filteredTrips.isEmpty
                ? LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Center(
                            child: Text(
                              'ไม่พบข้อมูลทริปในหมวดหมู่นี้',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  )
                : ListView.builder(
                    itemCount: _filteredTrips.length,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemBuilder: (context, index) {
                      return _buildTripCard(_filteredTrips[index]);
                    },
                  ),
          );
        }
        return const Center(child: Text('ไม่พบข้อมูล'));
      },
    );
  }

  Widget _buildTripCard(TripGetResponse trip) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 0,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              trip.name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    trip.coverimage,
                    width: 170,
                    height: 120,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 170,
                      height: 120,
                      color: Colors.grey[200],
                      child: const Icon(
                        Icons.image_not_supported_outlined,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ประเทศ ${trip.destinationZone}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                      Text(
                        'ระยะเวลา ${trip.duration} วัน',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                      Text(
                        'ราคา ${trip.price} บาท',
                        style: TextStyle(color: Colors.grey[800], fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => TripPage(idx: trip.idx),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                          ),
                          child: const Text('รายละเอียดเพิ่มเติม'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
