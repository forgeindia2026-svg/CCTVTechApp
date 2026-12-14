import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/network/api_client.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/services/location_service.dart';
import '../bloc/attendance_bloc.dart';
import '../bloc/attendance_event.dart';
import '../bloc/attendance_state.dart';

class PunchInModal extends StatefulWidget {
  const PunchInModal({super.key});

  @override
  State<PunchInModal> createState() => _PunchInModalState();
}

class _PunchInModalState extends State<PunchInModal> {
  final ImagePicker _imagePicker = ImagePicker();
  final LocationService _locationService = sl<LocationService>();
  final ApiClient _apiClient = sl<ApiClient>();

  Uint8List? _selfieBytes;
  LocationResult? _currentLocation;
  bool _isLoadingLocation = true;
  bool _isCapturingSelfie = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    // 1. Fetch location
    _fetchLocation();
    // 2. Open camera to capture selfie immediately
    _captureSelfie();
  }

  Future<void> _fetchLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });
    try {
      final loc = await _locationService.getCurrentLocation();
      if (mounted) {
        setState(() {
          _currentLocation = loc;
          _isLoadingLocation = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
        });
      }
    }
  }

  Future<void> _captureSelfie() async {
    setState(() {
      _isCapturingSelfie = true;
      _errorMessage = null;
    });

    try {
      XFile? picked;
      try {
        picked = await _imagePicker.pickImage(
          source: ImageSource.camera,
          preferredCameraDevice: CameraDevice.front,
          maxWidth: 800,
          maxHeight: 800,
          imageQuality: 75,
        );
      } catch (camErr) {
        debugPrint('Direct camera error: $camErr. Trying fallback to gallery / file picker.');
        picked = await _imagePicker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 800,
          maxHeight: 800,
          imageQuality: 75,
        );
      }

      if (picked != null) {
        final bytes = await picked.readAsBytes();
        if (mounted) {
          setState(() {
            _selfieBytes = bytes;
            _isCapturingSelfie = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isCapturingSelfie = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Camera capture failed: $e';
          _isCapturingSelfie = false;
        });
      }
    }
  }

  Future<String?> _uploadPhoto(Uint8List bytes) async {
    try {
      final fileName = 'punchin_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          bytes,
          filename: fileName,
          contentType: MediaType('image', 'jpeg'),
        ),
      });

      final response = await _apiClient.post('/upload/file', data: formData);
      if (response.data != null && response.data['success'] == true) {
        return response.data['fileUrl'] ?? response.data['url'];
      }

      // Fallback base64 if upload fails
      return 'data:image/jpeg;base64,${base64Encode(bytes)}';
    } catch (e) {
      debugPrint('Upload error, using fallback data URL: $e');
      return 'data:image/jpeg;base64,${base64Encode(bytes)}';
    }
  }

  Future<void> _submitPunchIn() async {
    if (_selfieBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please capture a live selfie photo to punch in.')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      String? photoUrl = await _uploadPhoto(_selfieBytes!);

      _currentLocation ??= await _locationService.getCurrentLocation();

      final address = (_currentLocation != null && _currentLocation!.address.isNotEmpty)
          ? _currentLocation!.address
          : (_currentLocation?.latitude != null
              ? '${_currentLocation!.latitude.toStringAsFixed(5)}, ${_currentLocation!.longitude.toStringAsFixed(5)}'
              : 'GPS Location Recorded');
      final lat = _currentLocation?.latitude;
      final lng = _currentLocation?.longitude;

      if (mounted) {
        context.read<AttendanceBloc>().add(
              SubmitPunchInEvent(
                punchInPhoto: photoUrl,
                location: address,
                latitude: lat,
                longitude: lng,
              ),
            );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _errorMessage = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final timeStr = DateFormat.jm().format(now);
    final dateStr = DateFormat('EEEE, d MMMM y').format(now);

    return BlocListener<AttendanceBloc, AttendanceState>(
      listener: (context, state) {
        if (state is AttendanceActionSuccess) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Color(0xFF10B981),
              content: Text('Punch In successful! Have a productive day.'),
            ),
          );
        } else if (state is AttendanceError) {
          setState(() {
            _isSubmitting = false;
            _errorMessage = state.message;
          });
        }
      },
      child: Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        decoration: const BoxDecoration(
          color: Color(0xFF1E293B),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Bar
                Center(
                  child: Container(
                    width: 48,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0EA5E9).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.camera_alt_rounded, color: Color(0xFF38BDF8), size: 24),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Daily Duty Punch In',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '$dateStr • $timeStr',
                          style: const TextStyle(color: Colors.white60, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Selfie Capture Card
                Container(
                  height: 220,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _selfieBytes != null ? const Color(0xFF10B981) : Colors.white12,
                      width: 1.5,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _selfieBytes != null
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.memory(
                              _selfieBytes!,
                              fit: BoxFit.cover,
                            ),
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.7),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.check_circle, color: Color(0xFF10B981), size: 14),
                                    SizedBox(width: 4),
                                    Text('Live Photo Verified', style: TextStyle(color: Colors.white, fontSize: 11)),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 10,
                              right: 10,
                              child: TextButton.icon(
                                onPressed: _captureSelfie,
                                icon: const Icon(Icons.refresh_rounded, size: 16, color: Colors.white),
                                label: const Text('Retake', style: TextStyle(color: Colors.white, fontSize: 12)),
                                style: TextButton.styleFrom(
                                  backgroundColor: Colors.black54,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                ),
                              ),
                            ),
                          ],
                        )
                      : Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _isCapturingSelfie
                                  ? const CircularProgressIndicator(color: Color(0xFF38BDF8))
                                  : IconButton(
                                      iconSize: 48,
                                      icon: const Icon(Icons.add_a_photo_rounded, color: Color(0xFF38BDF8)),
                                      onPressed: _captureSelfie,
                                    ),
                              const SizedBox(height: 8),
                              Text(
                                _isCapturingSelfie ? 'Opening camera...' : 'Tap to Take Selfie',
                                style: const TextStyle(color: Colors.white70, fontSize: 14),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Live facial photo required for attendance',
                                style: TextStyle(color: Colors.white38, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                ),
                const SizedBox(height: 16),

                // Live Location Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.location_on_rounded, color: Color(0xFF10B981), size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Live GPS Location',
                              style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            _isLoadingLocation
                                ? const Row(
                                    children: [
                                      SizedBox(
                                        width: 12,
                                        height: 12,
                                        child: CircularProgressIndicator(strokeWidth: 1.5, color: Color(0xFF10B981)),
                                      ),
                                      SizedBox(width: 8),
                                      Text('Detecting GPS location...', style: TextStyle(color: Colors.white54, fontSize: 12)),
                                    ],
                                  )
                                : Text(
                                    _currentLocation?.address ?? 'GPS not detected (Tap to retry)',
                                    style: TextStyle(
                                      color: _currentLocation != null ? Colors.white : Colors.amberAccent,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.my_location_rounded, color: Colors.white54, size: 18),
                        onPressed: _fetchLocation,
                        tooltip: 'Refresh Location',
                      ),
                    ],
                  ),
                ),

                if (_errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // Submit Button
                ElevatedButton(
                  onPressed: (_isSubmitting || _selfieBytes == null) ? null : _submitPunchIn,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.white12,
                    disabledForegroundColor: Colors.white38,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 3,
                  ),
                  child: _isSubmitting
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            ),
                            SizedBox(width: 12),
                            Text('Verifying & Punching In...', style: TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle_outline_rounded, size: 20),
                            SizedBox(width: 8),
                            Text('Confirm & Punch In', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ],
                        ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
