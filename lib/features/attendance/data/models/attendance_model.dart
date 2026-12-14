import 'package:intl/intl.dart';
import '../../domain/entities/attendance_entity.dart';

class AttendanceModel extends AttendanceEntity {
  const AttendanceModel({
    required super.id,
    required super.date,
    required super.checkInTime,
    super.checkOutTime,
    required super.checkInTimestamp,
    super.checkOutTimestamp,
    required super.status,
    required super.totalHours,
    super.notes,
    super.voiceNoteUrl,
    super.punchInPhoto,
    super.location,
    super.latitude,
    super.longitude,
    super.checkOutLocation,
    super.checkOutLatitude,
    super.checkOutLongitude,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    DateTime checkInTs = DateTime.now();
    if (json['checkInTimestamp'] != null) {
      final parsed = DateTime.tryParse(json['checkInTimestamp'].toString());
      if (parsed != null) checkInTs = parsed.toLocal();
    }

    DateTime? checkOutTs;
    if (json['checkOutTimestamp'] != null) {
      final parsed = DateTime.tryParse(json['checkOutTimestamp'].toString());
      if (parsed != null) checkOutTs = parsed.toLocal();
    }

    String dateStr = (json['date'] ?? '').toString().trim();
    if (dateStr.contains('T')) {
      dateStr = dateStr.split('T')[0];
    }
    if (dateStr.isEmpty) {
      dateStr = DateFormat('yyyy-MM-dd').format(checkInTs);
    }

    String inTime = (json['checkInTime'] ?? '').toString().trim();
    if (inTime.isEmpty) {
      inTime = DateFormat('hh:mm a').format(checkInTs);
    }

    String? outTime = json['checkOutTime']?.toString().trim();
    if ((outTime == null || outTime.isEmpty) && checkOutTs != null) {
      outTime = DateFormat('hh:mm a').format(checkOutTs);
    }

    return AttendanceModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      date: dateStr,
      checkInTime: inTime,
      checkOutTime: outTime,
      checkInTimestamp: checkInTs,
      checkOutTimestamp: checkOutTs,
      status: (json['status'] ?? 'PRESENT').toString(),
      totalHours: (json['totalHours'] ?? 0).toDouble(),
      notes: json['notes'],
      voiceNoteUrl: json['voiceNoteUrl'],
      punchInPhoto: json['punchInPhoto'],
      location: json['location'],
      latitude: json['latitude'] != null ? (json['latitude'] as num).toDouble() : null,
      longitude: json['longitude'] != null ? (json['longitude'] as num).toDouble() : null,
      checkOutLocation: json['checkOutLocation'],
      checkOutLatitude: json['checkOutLatitude'] != null ? (json['checkOutLatitude'] as num).toDouble() : null,
      checkOutLongitude: json['checkOutLongitude'] != null ? (json['checkOutLongitude'] as num).toDouble() : null,
    );
  }
}
