import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'dart:io';

import '../bloc/attendance_bloc.dart';
import '../bloc/attendance_event.dart';
import '../bloc/attendance_state.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/services/location_service.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class PunchOutModal extends StatefulWidget {
  const PunchOutModal({super.key});

  @override
  State<PunchOutModal> createState() => _PunchOutModalState();
}

class _PunchOutModalState extends State<PunchOutModal> {
  final TextEditingController _notesController = TextEditingController();
  final AudioRecorder _audioRecorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final LocationService _locationService = sl<LocationService>();
  
  bool _isRecording = false;
  int _recordSeconds = 0;
  Timer? _recordTimer;
  String? _audioPath;
  bool _isPlaying = false;
  bool _isUploading = false;
  LocationResult? _punchOutLocation;
  bool _isLoadingLocation = true;
  String? _errorMessage;
  
  @override
  void initState() {
    super.initState();
    _fetchLocation();
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      }
    });
  }

  Future<void> _fetchLocation() async {
    setState(() => _isLoadingLocation = true);
    try {
      final loc = await _locationService.getCurrentLocation();
      if (mounted) {
        setState(() {
          _punchOutLocation = loc;
          _isLoadingLocation = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingLocation = false);
    }
  }

  @override
  void dispose() {
    _recordTimer?.cancel();
    _notesController.dispose();
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    try {
      bool hasPermission = await _audioRecorder.hasPermission();
      if (!hasPermission) {
        final status = await Permission.microphone.request();
        hasPermission = status.isGranted;
      }
      if (!hasPermission) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Colors.redAccent,
              content: Text('Microphone permission is required to record voice notes.'),
            ),
          );
        }
        return;
      }

      if (await _audioRecorder.isRecording()) {
        await _audioRecorder.stop();
      }

      String path = '';
      if (!kIsWeb) {
        final dir = await getApplicationDocumentsDirectory();
        final voiceDir = Directory('${dir.path}/voice_notes');
        if (!await voiceDir.exists()) {
          await voiceDir.create(recursive: true);
        }
        path = '${voiceDir.path}/duty_logout_${DateTime.now().millisecondsSinceEpoch}.m4a';
      }
      
      await _audioRecorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: path,
      );

      _recordTimer?.cancel();
      _recordSeconds = 0;
      _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _recordSeconds++);
      });

      if (mounted) {
        setState(() {
          _isRecording = true;
          _audioPath = null;
        });
      }
    } catch (e) {
      debugPrint('Error starting record: $e');
      _recordTimer?.cancel();
      if (mounted) {
        setState(() => _isRecording = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not start recording: $e')),
        );
      }
    }
  }

  Future<void> _stopRecording() async {
    try {
      _recordTimer?.cancel();
      if (!_isRecording && !(await _audioRecorder.isRecording())) return;
      final path = await _audioRecorder.stop();
      if (mounted) {
        setState(() {
          _isRecording = false;
          _audioPath = path;
        });
      }
    } catch (e) {
      debugPrint('Error stopping record: $e');
      _recordTimer?.cancel();
      if (mounted) {
        setState(() => _isRecording = false);
      }
    }
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      await _stopRecording();
    } else {
      await _startRecording();
    }
  }

  Future<void> _playAudio() async {
    if (_audioPath != null) {
      if (_isPlaying) {
        await _audioPlayer.pause();
      } else {
        if (kIsWeb) {
          await _audioPlayer.play(UrlSource(_audioPath!));
        } else {
          await _audioPlayer.play(DeviceFileSource(_audioPath!));
        }
      }
    }
  }

  Future<String?> _uploadAudio(String path) async {
    try {
      final apiClient = sl<ApiClient>();
      final bytes = await XFile(path).readAsBytes();
      if (bytes.isEmpty) return null;

      final fileName = 'voice_note_${DateTime.now().millisecondsSinceEpoch}.m4a';
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          bytes,
          filename: fileName,
          contentType: MediaType('audio', 'm4a'),
        ),
        'audio': MultipartFile.fromBytes(
          bytes,
          filename: fileName,
          contentType: MediaType('audio', 'm4a'),
        ),
      });
      
      Response response;
      try {
        response = await apiClient.post('/upload/file', data: formData);
      } catch (_) {
        response = await apiClient.post('/upload', data: formData);
      }

      if (response.data != null && response.data is Map) {
        return response.data['fileUrl'] ??
            response.data['url'] ??
            (response.data['data'] is Map ? response.data['data']['url'] : null);
      }
      return null;
    } catch (e) {
      debugPrint('Upload error: $e');
      return null;
    }
  }

  Future<void> _submitReport() async {
    // If still recording when submit is tapped, stop recording first
    if (_isRecording) {
      await _stopRecording();
    }

    final notes = _notesController.text.trim();
    if (_audioPath == null && notes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.orangeAccent,
          content: Text('Please record today\'s work voice note or enter notes to submit duty logout!'),
        ),
      );
      return;
    }

    final finalNotes = notes.isNotEmpty 
        ? notes 
        : (_audioPath != null ? 'Daily work voice summary recorded' : 'Duty completed successfully');

    setState(() {
      _isUploading = true;
      _errorMessage = null;
    });

    try {
      String voiceUrl = '';
      if (_audioPath != null) {
        final uploadedUrl = await _uploadAudio(_audioPath!);
        if (uploadedUrl != null) voiceUrl = uploadedUrl;
      }

      _punchOutLocation ??= await _locationService.getCurrentLocation();

      final locationStr = (_punchOutLocation != null && _punchOutLocation!.address.isNotEmpty)
          ? _punchOutLocation!.address
          : (_punchOutLocation?.latitude != null
              ? '${_punchOutLocation!.latitude.toStringAsFixed(5)}, ${_punchOutLocation!.longitude.toStringAsFixed(5)}'
              : 'Punch Out Location Recorded');
      final lat = _punchOutLocation?.latitude;
      final lng = _punchOutLocation?.longitude;

      if (mounted) {
        context.read<AttendanceBloc>().add(
              SubmitPunchOutEvent(
                notes: finalNotes,
                voiceNoteUrl: voiceUrl,
                checkOutLocation: locationStr,
                checkOutLatitude: lat,
                checkOutLongitude: lng,
              ),
            );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isUploading = false;
          _errorMessage = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AttendanceBloc, AttendanceState>(
      listener: (context, state) {
        if (state is AttendanceActionSuccess) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Color(0xFF10B981),
              content: Text('Punch Out successful! Have a good evening.'),
            ),
          );
        } else if (state is AttendanceError) {
          setState(() {
            _isUploading = false;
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
                        color: const Color(0xFFEF4444).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.logout_rounded, color: Color(0xFFF87171), size: 24),
                    ),
                    const SizedBox(width: 14),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'End of Day Duty Report',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        Text(
                          'Record daily work summary & punch out',
                          style: TextStyle(color: Colors.white60, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Punch Out Location Card
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on_rounded, color: Color(0xFF38BDF8), size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _isLoadingLocation
                            ? const Text('Detecting Punch-Out GPS location...', style: TextStyle(color: Colors.white54, fontSize: 12))
                            : Text(
                                _punchOutLocation?.address ?? 'GPS location pending (Tap refresh)',
                                style: TextStyle(
                                  color: _punchOutLocation != null ? Colors.white : Colors.amberAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh_rounded, color: Colors.white54, size: 16),
                        onPressed: _fetchLocation,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Voice Note Recorder Card (User highlighted in voice note!)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _audioPath != null ? const Color(0xFF10B981) : Colors.white10,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.mic_rounded,
                            color: _audioPath != null ? const Color(0xFF10B981) : const Color(0xFF38BDF8),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Daily Work Voice Note',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          const Spacer(),
                          if (_audioPath != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text('Recorded', style: TextStyle(color: Color(0xFF10B981), fontSize: 11)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: _toggleRecording,
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _isRecording
                                ? Colors.redAccent
                                : const Color(0xFF38BDF8).withValues(alpha: 0.15),
                            border: Border.all(
                              color: _isRecording ? Colors.red : const Color(0xFF38BDF8),
                              width: 2,
                            ),
                            boxShadow: _isRecording
                                ? [
                                    BoxShadow(
                                      color: Colors.redAccent.withValues(alpha: 0.5),
                                      blurRadius: 15,
                                      spreadRadius: 2,
                                    )
                                  ]
                                : null,
                          ),
                          child: Icon(
                            _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                            size: 34,
                            color: _isRecording ? Colors.white : const Color(0xFF38BDF8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _isRecording
                            ? '🔴 Recording: ${(_recordSeconds ~/ 60).toString().padLeft(2, '0')}:${(_recordSeconds % 60).toString().padLeft(2, '0')} (Tap to Stop)'
                            : (_audioPath != null
                                ? '✅ Voice note recorded! (Tap mic to re-record)'
                                : 'Tap mic to record today\'s work summary'),
                        style: TextStyle(
                          color: _isRecording ? Colors.redAccent : (_audioPath != null ? const Color(0xFF10B981) : Colors.white60),
                          fontSize: 12,
                          fontWeight: _isRecording ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      if (_audioPath != null && !_isRecording) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white10,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                icon: Icon(_isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded),
                                color: const Color(0xFF38BDF8),
                                iconSize: 34,
                                onPressed: _playAudio,
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  'Voice summary ready for upload',
                                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                                onPressed: () {
                                  setState(() {
                                    _audioPath = null;
                                  });
                                },
                                tooltip: 'Delete & Re-record',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Written Notes Field
                TextField(
                  controller: _notesController,
                  maxLines: 3,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Work notes (Optional if voice note recorded)',
                    hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                    filled: true,
                    fillColor: const Color(0xFF0F172A),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Colors.white12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Colors.white12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFF38BDF8)),
                    ),
                  ),
                ),

                if (_errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(_errorMessage!, style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
                ],

                const SizedBox(height: 24),

                ElevatedButton(
                  onPressed: _isUploading ? null : _submitReport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.white12,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 3,
                  ),
                  child: _isUploading
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                            SizedBox(width: 12),
                            Text('Uploading & Punching Out...', style: TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle_outline_rounded, size: 20),
                            SizedBox(width: 8),
                            Text('Submit Work Report & Punch Out', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
