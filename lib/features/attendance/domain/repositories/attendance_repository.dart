import '../entities/attendance_entity.dart';

abstract class AttendanceRepository {
  Future<AttendanceEntity?> getTodayAttendance();
  Future<AttendanceEntity> punchIn({
    String? punchInPhoto,
    String? location,
    double? latitude,
    double? longitude,
  });
  Future<AttendanceEntity> punchOut({
    required String notes,
    required String voiceNoteUrl,
    String? checkOutLocation,
    double? checkOutLatitude,
    double? checkOutLongitude,
  });
  Future<List<AttendanceEntity>> getAttendanceHistory();
}
