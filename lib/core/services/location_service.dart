import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;

class LocationResult {
  final double latitude;
  final double longitude;
  final String address;

  const LocationResult({
    required this.latitude,
    required this.longitude,
    required this.address,
  });

  @override
  String toString() => 'LocationResult(lat: $latitude, lng: $longitude, address: $address)';
}

abstract class LocationService {
  Future<LocationResult?> getCurrentLocation();
  Future<bool> checkAndRequestPermission();
}

class LocationServiceImpl implements LocationService {
  @override
  Future<bool> checkAndRequestPermission() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('⚠️ Device location service is disabled');
        // Still check permissions, might be prompted by system
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          debugPrint('⚠️ Location permission denied by user');
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint('⚠️ Location permission denied forever');
        return false;
      }

      return true;
    } catch (e) {
      debugPrint('Location permission error: $e');
      return false;
    }
  }

  @override
  Future<LocationResult?> getCurrentLocation() async {
    try {
      final hasPermission = await checkAndRequestPermission();
      if (!hasPermission) {
        debugPrint('Location permission not granted');
        // Try getting last known position even if permission was previously granted
      }

      Position? position;

      // 1. Try to get last known position first as instantaneous fallback
      try {
        position = await Geolocator.getLastKnownPosition();
      } catch (_) {}

      // 2. Fetch fresh position with reasonable timeout and medium accuracy for fast lock
      try {
        final freshPosition = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 8),
          ),
        );
        position = freshPosition;
      } catch (posErr) {
        debugPrint('getCurrentPosition medium timeout: $posErr, using fallback position: $position');
        if (position == null) {
          try {
            position = await Geolocator.getCurrentPosition(
              locationSettings: const LocationSettings(
                accuracy: LocationAccuracy.low,
                timeLimit: Duration(seconds: 5),
              ),
            );
          } catch (_) {}
        }
      }

      if (position == null) {
        debugPrint('❌ Unable to get any position coordinates');
        return null;
      }

      String address = '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';

      // 3. Reverse Geocode via native platform (geocoding plugin)
      bool geocoded = false;
      if (!kIsWeb) {
        try {
          List<Placemark> placemarks = await placemarkFromCoordinates(
            position.latitude,
            position.longitude,
          );

          if (placemarks.isNotEmpty) {
            final p = placemarks.first;
            final parts = <String>[];
            if (p.subLocality != null && p.subLocality!.isNotEmpty) {
              parts.add(p.subLocality!);
            } else if (p.street != null && p.street!.isNotEmpty) {
              parts.add(p.street!);
            }

            if (p.locality != null && p.locality!.isNotEmpty) {
              parts.add(p.locality!);
            } else if (p.subAdministrativeArea != null && p.subAdministrativeArea!.isNotEmpty) {
              parts.add(p.subAdministrativeArea!);
            }

            if (p.administrativeArea != null && p.administrativeArea!.isNotEmpty && parts.length < 2) {
              parts.add(p.administrativeArea!);
            }

            if (parts.isNotEmpty) {
              address = parts.join(', ');
              geocoded = true;
            }
          }
        } catch (geoErr) {
          debugPrint('Placemark geocoding error: $geoErr');
        }
      }

      // 4. If native geocoding failed, use HTTP reverse geocoding fallback (Nominatim)
      if (!geocoded) {
        try {
          final osmAddress = await _reverseGeocodeNominatim(position.latitude, position.longitude);
          if (osmAddress != null && osmAddress.isNotEmpty) {
            address = osmAddress;
            geocoded = true;
          }
        } catch (osmErr) {
          debugPrint('OSM geocoding fallback error: $osmErr');
        }
      }

      return LocationResult(
        latitude: position.latitude,
        longitude: position.longitude,
        address: address,
      );
    } catch (e) {
      debugPrint('Error getting current location: $e');
      return null;
    }
  }

  Future<String?> _reverseGeocodeNominatim(double lat, double lng) async {
    try {
      final url = Uri.parse('https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lng&zoom=18&addressdetails=1');
      final response = await http.get(
        url,
        headers: {'User-Agent': 'SKTechTechnicianApp/1.0'},
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is Map) {
          final addressMap = data['address'] as Map?;
          if (addressMap != null) {
            final parts = <String>[];
            final locality = addressMap['suburb'] ?? addressMap['neighbourhood'] ?? addressMap['residential'] ?? addressMap['road'];
            final city = addressMap['city'] ?? addressMap['town'] ?? addressMap['village'] ?? addressMap['county'];
            final state = addressMap['state'];

            if (locality != null && locality.toString().isNotEmpty) parts.add(locality.toString());
            if (city != null && city.toString().isNotEmpty) parts.add(city.toString());
            if (state != null && state.toString().isNotEmpty && parts.length < 2) parts.add(state.toString());

            if (parts.isNotEmpty) return parts.join(', ');
          }
          if (data['display_name'] != null) {
            return data['display_name'].toString().split(',').take(3).join(', ');
          }
        }
      }
    } catch (_) {}
    return null;
  }
}
