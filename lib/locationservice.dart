import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Location {
  final int id;
  final String name;

  Location({required this.id, required this.name});

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(id: json['id'], name: json['name']);
  }
}

class LocationService {
  LocationService._privateConstructor();
  static final LocationService _instance =
      LocationService._privateConstructor();
  factory LocationService() {
    return _instance;
  }

  List<Location>? _locations;
  static const String _apiUrl = 'https://adhimeds.in/api/v2/locationlist/';

  Future<void> _fetchAndCacheLocations() async {
    try {
      final response = await http.get(Uri.parse(_apiUrl));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _locations = data.map((json) => Location.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load locations from API');
      }
    } catch (e) {
      throw Exception('Error fetching locations: $e');
    }
  }

  Future<String> getLocationName(int id) async {
    if (_locations == null) {
      await _fetchAndCacheLocations();
    }

    try {
      final location = _locations!.firstWhere((location) => location.id == id);
      return location.name;
    } catch (e) {
      return 'ID not found';
    }
  }
}

class LocationNameWidget extends StatelessWidget {
  final int locationId;

  const LocationNameWidget({super.key, required this.locationId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: LocationService().getLocationName(locationId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Text('Loading...');
        }
        if (snapshot.hasError) {
          return Text('Error', style: TextStyle(color: Colors.red.shade700));
        }
        if (snapshot.hasData) {
          return Text(
            snapshot.data!,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          );
        }
        return const Text('Unknown');
      },
    );
  }
}
