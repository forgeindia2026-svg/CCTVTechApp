import '../entities/attendance_entity.dart';
import '../repositories/attendance_repository.dart';

class GetTodayAttendanceUseCase {
  final AttendanceRepository repository;
  GetTodayAttendanceUseCase(this.repository);
  Future<AttendanceEntity?> execute() => repository.getTodayAttendance();
}

class PunchInUseCase {
  final AttendanceRepository repository;
  PunchInUseCase(this.repository);
  Future<AttendanceEntity> execute({
    String? punchInPhoto,
    String? location,
    double? latitude,
    double? longitude,
  }) => repository.punchIn(
        punchInPhoto: punchInPhoto,
        location: location,
        latitude: latitude,
        longitude: longitude,
      );
}

class PunchOutUseCase {
  final AttendanceRepository repository;
  PunchOutUseCase(this.repository);
  Future<AttendanceEntity> execute({
    required String notes,
    required String voiceNoteUrl,
    String? checkOutLocation,
    double? checkOutLatitude,
    double? checkOutLongitude,
  }) =>
      repository.punchOut(
        notes: notes,
        voiceNoteUrl: voiceNoteUrl,
        checkOutLocation: checkOutLocation,
        checkOutLatitude: checkOutLatitude,
        checkOutLongitude: checkOutLongitude,
      );
}

class GetAttendanceHistoryUseCase {
  final AttendanceRepository repository;
  GetAttendanceHistoryUseCase(this.repository);
  Future<List<AttendanceEntity>> execute() => repository.getAttendanceHistory();
}
