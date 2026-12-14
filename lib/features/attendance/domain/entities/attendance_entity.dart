import 'package:equatable/equatable.dart';

class AttendanceEntity extends Equatable {
  final String id;
  final String date;
  final String checkInTime;
  final String? checkOutTime;
  final DateTime checkInTimestamp;
  final DateTime? checkOutTimestamp;
  final String status;
  final double totalHours;
  final String? notes;
  final String? voiceNoteUrl;
  final String? punchInPhoto;
  final String? location;
  final double? latitude;
  final double? longitude;
  final String? checkOutLocation;
  final double? checkOutLatitude;
  final double? checkOutLongitude;

  const AttendanceEntity({
    required this.id,
    required this.date,
    required this.checkInTime,
    this.checkOutTime,
    required this.checkInTimestamp,
    this.checkOutTimestamp,
    required this.status,
    required this.totalHours,
    this.notes,
    this.voiceNoteUrl,
    this.punchInPhoto,
    this.location,
    this.latitude,
    this.longitude,
    this.checkOutLocation,
    this.checkOutLatitude,
    this.checkOutLongitude,
  });

  @override
  List<Object?> get props => [
        id,
        date,
        checkInTime,
        checkOutTime,
        checkInTimestamp,
        checkOutTimestamp,
        status,
        totalHours,
        notes,
        voiceNoteUrl,
        punchInPhoto,
        location,
        latitude,
        longitude,
        checkOutLocation,
        checkOutLatitude,
        checkOutLongitude,
      ];
}
